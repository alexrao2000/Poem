extends RefCounted
## Reproducible starting positions, built from the ordinary campaign rules.
const CARTERS_COMPANY=["lyra","oren","sera","ivo","recruit_sable","recruit_meret"]
const GARDEN_COMPANY=["lyra","oren","ivo","elian","hale","sera"]
const THREE_STAVES_COMPANY={"lyra":Vector2i(3,4),"oren":Vector2i(4,6),"sera":Vector2i(3,1),"ivo":Vector2i(2,3),"esme":Vector2i(3,5),"galen":Vector2i(3,6)}
const BRIAR_COMPANY={"lyra":Vector2i(10,5),"recruit_meret":Vector2i(9,6),"sera":Vector2i(9,5),"recruit_linnet":Vector2i(8,5)}
const FLOUR_TRACK_COMPANY=["lyra","oren","ivo","una","sera","bram"]
const LOCKKEEPERS_COMPANY=["lyra","oren","sera","recruit_meret","recruit_sable","bram"]
const TOW_RING_COMPANY={"lyra":Vector2i(3,3),"ari":Vector2i(7,10),"bram":Vector2i(7,9),"ivo":Vector2i(6,10)}
const COUNCIL_COMPANY={"lyra":Vector2i(11,21),"recruit_jory":Vector2i(20,20),"recruit_sable":Vector2i(19,7),
 "recruit_tem":Vector2i(35,8),"recruit_arden":Vector2i(39,13),"recruit_linnet":Vector2i(25,21)}
const COUNCIL_FERRY_COMPANY={"lyra":Vector2i(27,21),"recruit_jory":Vector2i(29,21),"recruit_sable":Vector2i(28,21),"recruit_linnet":Vector2i(30,16)}
const COUNCIL_MEDICINE_COMPANY={"lyra":Vector2i(11,21),"recruit_jory":Vector2i(30,16),"recruit_meret":Vector2i(17,7),"recruit_tem":Vector2i(16,7)}
const COUNCIL_TOWPATH_COMPANY={"lyra":Vector2i(28,16),"recruit_jory":Vector2i(29,21),"recruit_sable":Vector2i(30,21),"recruit_linnet":Vector2i(28,21)}
const COUNTERMARCH_COMPANY={"lyra":Vector2i(37,4),"recruit_jory":Vector2i(36,7),"recruit_sable":Vector2i(19,7),"recruit_linnet":Vector2i(39,5)}
const VALLEY_COMPANY={"lyra":Vector2i(17,12),"bram":Vector2i(14,6),"sera":Vector2i(17,9),"oren":Vector2i(24,15)}
const STAIR_COMPANY={"lyra":Vector2i(9,4),"recruit_arden":Vector2i(9,2),"recruit_sable":Vector2i(10,3),"recruit_linnet":Vector2i(10,4)}
const LUNGE_COMPANY={"lyra":Vector2i(7,2),"recruit_arden":Vector2i(11,3),"recruit_sable":Vector2i(10,3),"recruit_linnet":Vector2i(10,4)}
const DRIVE_COMPANY={"lyra":Vector2i(7,7),"sera":Vector2i(6,8),"recruit_sable":Vector2i(7,5),"recruit_meret":Vector2i(6,6)}
const WAGON_COMPANY={"lyra":Vector2i(10,4),"mara":Vector2i(21,10),"sera":Vector2i(22,11),"tarin":Vector2i(21,13)}
const SHUTTER_COMPANY={"lyra":Vector2i(3,2),"recruit_arden":Vector2i(5,2),"recruit_sable":Vector2i(7,15),"recruit_linnet":Vector2i(9,15)}
const ARCHIVE_FRONTS={"lyra":Vector2i(12,4),"recruit_arden":Vector2i(13,4),"recruit_linnet":Vector2i(9,16),"recruit_tem":Vector2i(9,17)}
const ARCHIVE_CROSSING={"lyra":Vector2i(6,18),"mara":Vector2i(7,17),"recruit_linnet":Vector2i(7,16),"recruit_tem":Vector2i(8,17)}
const ARCHIVE_PUNT={"lyra":Vector2i(6,16),"mara":Vector2i(7,17),"recruit_linnet":Vector2i(7,16),"recruit_sable":Vector2i(7,15)}
const ARCHIVE_INTAKE={"lyra":Vector2i(7,17),"recruit_sable":Vector2i(9,17),"recruit_meret":Vector2i(6,18),"recruit_tem":Vector2i(10,20)}
const ARCHIVE_ANWEN={"lyra":Vector2i(10,16),"recruit_sable":Vector2i(13,17),"recruit_linnet":Vector2i(14,19),"recruit_tem":Vector2i(12,19)}
const ARCHIVE_MARTA={"lyra":Vector2i(27,21),"recruit_sable":Vector2i(28,20),"recruit_linnet":Vector2i(27,20),"recruit_tem":Vector2i(31,18)}
const ARCHIVE_WITHDRAWAL={"lyra":Vector2i(6,18),"mara":Vector2i(7,16),"recruit_sable":Vector2i(7,17),"recruit_arden":Vector2i(8,17),"recruit_tem":Vector2i(9,17)}
const CHARTER_TRIAGE={"lyra":Vector2i(15,10),"sera":Vector2i(19,12),"oren":Vector2i(19,16),"recruit_meret":Vector2i(18,12),"recruit_linnet":Vector2i(21,16)}
const CHARTER_RECOVERY={"lyra":Vector2i(15,10),"ivo":Vector2i(18,12),"esme":Vector2i(21,16),"recruit_meret":Vector2i(19,12),"recruit_linnet":Vector2i(19,16)}
const CHARTER_WARDS={"lyra":Vector2i(19,12),"oren":Vector2i(19,16),"recruit_meret":Vector2i(18,12),"recruit_linnet":Vector2i(20,16)}
const CHARTER_TRANSFERS={"lyra":Vector2i(6,16),"recruit_sable":Vector2i(7,15),"recruit_meret":Vector2i(7,16),"recruit_linnet":Vector2i(7,17)}
const MILL_GATHER={"lyra":Vector2i(2,6),"oren":Vector2i(1,5),"recruit_meret":Vector2i(2,5),"recruit_linnet":Vector2i(2,4)}
const MILL_VENGEANCE={"lyra":Vector2i(7,6),"mara":Vector2i(8,7),"ivo":Vector2i(7,7),"recruit_arden":Vector2i(7,8)}
const MILL_CHARGE={"lyra":Vector2i(4,5),"recruit_jory":Vector2i(5,6),"recruit_linnet":Vector2i(5,5),"recruit_sable":Vector2i(4,6)}
const FOLIO_COMPANY={"lyra":Vector2i(8,10),"oren":Vector2i(9,8),"sera":Vector2i(6,8),"ivo":Vector2i(5,10)}
const GREYWOOD_RAIN={"id":"greywood_rain_sight","title":"When the creek disappears","chapter":2,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","forecast_rain","scouting_reports","tactical_rewind"],
 "rules":"Sera can just see the Creek watch. The storm arrives next turn. Lyra and Oren have reached the lower crossing.",
 "steps":"End the phase and watch the far bank disappear. Move Sera east along the boards or raise her lantern to see the watch again. Once she leaves the lamp tile, have Ivo open its shutter to keep the landing in sight."}
const GREYWOOD_RAIN_COMPANY={"lyra":Vector2i(20,15),"oren":Vector2i(21,16),"ivo":Vector2i(21,8),"sera":Vector2i(22,8)}
const GREYWOOD_ENEMY_SCOUT={"id":"greywood_enemy_scout","title":"Beyond the watch’s sight","chapter":2,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","enemy_scouting","forecast_rain","scouting_reports","tactical_rewind"],
 "rules":"Sera stands five tiles from the Creek watch. The downpour limits his sight to four tiles.",
 "steps":"End the player phase to hold the landing unseen. Reload this setup and turn off Enemy scouting to see the watch cross the bridge and shoot."}
const GREYWOOD_ENEMY_SEARCH={"id":"greywood_enemy_search","title":"Tracks in the rain","chapter":2,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","enemy_scouting","enemy_search","forecast_rain","scouting_reports","tactical_rewind"],
 "rules":"The Creek watch saw Sera at the upper landing before the rain. She has slipped two tiles west.",
 "steps":"End the player phase to see the watch check the empty landing. Reload and turn off Search last sightings to keep him on the far bank."}
const FOLIO_SCOUT={"id":"folio_upper_ink","title":"The hidden ink well","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","engineering"],
 "rules":"The Unwritten Road · Sera is just outside sight of the upper ink well. Oren is four tiles west of it.",
 "steps":"Raise Sera’s lantern. Inspect the well with J to see the three squares it will paint. Move Oren onto the well and choose Draw an ink road."}
const FOLIO_WALL={"id":"folio_wall_sight","title":"Around the paper wall","chapter":0,
 "permadeath":false,"action_saves":false,"death_door":true,"flags":["fog","fog_walls","engineering"],
 "rules":"The Unwritten Road · Sera is in the lee of a folded wall. The Binder’s Page cutter is just on the other side.",
 "steps":"Preview Raise lantern. Then move Sera one square south and one east around the wall to reveal the Page cutter. Target it with her bow or undo to return to cover."}
const FOLIO_BLOT={"id":"folio_blot_road","title":"The ink behind us","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","engineering","ink_blotting","tactical_rewind"],
 "rules":"The upper crossing is drawn. Ivo is still on it, and Oren has reached the far bank.",
 "steps":"Select Oren to see why the crossing cannot close yet. Move Ivo to the square just south of Oren and wait. Then blot out the road with Oren. Sera can redraw it at the inkwell."}
const FOLIO_SETUPS=[FOLIO_SCOUT,FOLIO_WALL,FOLIO_BLOT]
const FOLIO_OPENING_FORK={"id":"folio_opening_fork","title":"One stroke at the bend","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","tactical_rewind"],
 "rules":"The Unwritten Road · The Binder has dropped the company beside a dry road and a well with ink for one stroke.",
 "steps":"Move Lyra one tile east to the well. Paint east to expose the Red ink keeper or paint north under the trees. Use Phase recall to try both routes."}
const FOLIO_REWRITE={"id":"folio_rewrite","title":"A second stroke","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","scouting_reports","engineering","tactical_rewind"],
 "rules":"The Unwritten Road · The east road is open and the well still holds its ink. Oren is on the well and the road is clear.",
 "steps":"Select Oren and inspect Redirect ink north. Gold marks new sight. Violet marks where fog will return. Draw the north road, then press I to find the Red ink keeper’s last sighting. Phase recall restores the east road."}
const FOLIO_RUNNER={"id":"folio_paper_runner","title":"A runner in the margin","chapter":0,
 "permadeath":true,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","paper_runners","tactical_rewind","death_legacies","sacrifice_cost"],
 "rules":"The Unwritten Road · The Binder left a blank corner below the first inkwell. Ivo can fold it into a scout.",
 "steps":"Select Ivo and choose Fold a runner. Place it one tile east. Move it two tiles north to the inkwell and draw the road to reveal the far bank."}
const FOLIO_CROOKED={"id":"folio_crooked_road","title":"The crooked line","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","ink_blotting","tactical_rewind"],
 "rules":"The Binder’s Folio · Oren stands at the middle well. The wall shelters a patrol on the far bank.",
 "steps":"Select Oren and preview Draw an ink road. Paint the bend to reveal the hidden watch, then cross with Sera. Units on either bank can blot out an empty road."}
const CROOKED_PLACEMENT={"oren":Vector2i(13,12),"sera":Vector2i(13,13),"lyra":Vector2i(13,11),"ivo":Vector2i(12,14),"Upper margin watch":Vector2i(19,13)}
const FOLIO_DOOR={"id":"folio_paper_door","title":"A door between the lines","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","tactical_rewind"],
 "rules":"The Binder’s Folio · A paper wall hides the Page cutter. Oren stands at a small inkwell near the wall.",
 "steps":"Select Oren and preview Draw a door. Unfold the shortcut to reveal the guard. Send an ally past the door to paint a second path from the crooked well."}
const DOOR_PLACEMENT={"lyra":Vector2i(9,12),"oren":Vector2i(10,13),"sera":Vector2i(8,12),"ivo":Vector2i(8,13),"Page cutter":Vector2i(12,13)}
const FOLIO_ENGRAVER={"id":"folio_engravers_well","title":"The engraver’s shortcut","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","scouting_reports","tactical_rewind"],
 "rules":"The Unwritten Road · Oren is at the engraver’s well. The Upper margin watch is out of sight across the river.",
 "steps":"Paint the road to reveal the longbow. Move Lyra one tile east and wait. Next turn, send her to (17, 4) and use Press ink road. Violet shows where fog will return. Leave the crossing empty until turn three to see it fade instead."}
const ENGRAVER_PLACEMENT={"lyra":Vector2i(12,3),"oren":Vector2i(13,4),"sera":Vector2i(13,5),"ivo":Vector2i(12,5)}
const FOLIO_BINDING_LIGHT={"id":"folio_binding_light","title":"Light across the binding","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","scouting_reports","tactical_rewind"],
 "rules":"The Binder’s Folio · Oren has a brush, but he needs a scout to show him where the stroke should land.",
 "steps":"Select Oren to inspect the well. Move Sera to (13, 17), or have Ivo raise his lantern. Then select Oren and draw the road to the binding shelter. The guard comes into view when the road reaches the far bank."}
const BINDING_PLACEMENT={"lyra":Vector2i(12,19),"oren":Vector2i(13,18),"sera":Vector2i(12,16),"ivo":Vector2i(12,18)}
const FOLIO_BLUE_INK={"id":"folio_blue_ink","title":"The last blue ink","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","tactical_rewind"],
 "rules":"The Unwritten Road · Both blue wells feed from the same supply. Drawing at one closes the other for the rest of the battle.",
 "steps":"Select Oren and draw the upper road to light the clasp approach for two turns. Select Lyra to see the dry well. Use Phase recall and have Lyra draw a lasting southern route instead."}
const INK_PLACEMENT={"lyra":Vector2i(22,17),"oren":Vector2i(22,9),"sera":Vector2i(19,8),"ivo":Vector2i(21,12)}
const FOLIO_ERASER={"id":"folio_eraser","title":"Keep the road in ink","chapter":0,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","enemy_ink_erasers","tactical_rewind"],
 "rules":"The Unwritten Road · The northern crossing is open. The Rubric guard has assembled beyond the landing.",
 "steps":"End the phase to see the guard erase the road. Oren can redraw it at the well. Restart the setup to send Lyra onto the landing or leave Sera on the span to keep it open."}
const FOLIO_ESCORT={"id":"folio_margin_engraver","title":"The map beneath the ink","chapter":1,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","civilians","evacuation","ink_blotting","tactical_rewind"],
 "rules":"The Last Margin · Oren is at the gilded nib. Elsi is beside him, and the Slit keeper is hidden beyond the river.",
 "steps":"Have Oren draw an ink road. Send Sera and Lyra across to clear the Slit keeper and cover Elsi. Keep the company on the page until she reaches the far bank."}
const FOLIO_FADE={"id":"folio_fading_ink","title":"Two turns of ink","chapter":1,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","evacuation","tactical_rewind"],
 "rules":"The Last Margin · Oren is at the north nib. His road will light the far bank for two turns.",
 "steps":"Have Oren draw the road to reveal the Margin bow. Inspect the road to see when it fades. End two phases with the span empty, then draw it again when the fog returns."}
const FOLIO_RETURN={"id":"folio_return_well","title":"The brush on the far bank","chapter":1,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","evacuation","tactical_rewind"],
 "rules":"The Last Margin · The north road has dried with Lyra on the far bank. Fog hides the scribe on the company’s side of the river.",
 "steps":"Select Lyra at the return well and inspect Redraw ink road. Paint back toward the company to reveal the scribe and reopen the crossing."}
const RETURN_WELL_COMPANY={"lyra":Vector2i(28,10),"oren":Vector2i(24,14),"sera":Vector2i(22,16),"ivo":Vector2i(23,15)}
const FOLIO_FOLD_PASSAGE={"id":"folio_fold_passage","title":"The road in two strokes","chapter":1,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","evacuation","tactical_rewind"],
 "rules":"The Last Margin · Oren is at the central well. A fold in the river hides a second nib.",
 "steps":"Have Oren draw the first road. Move Sera onto the fold and draw the second road to reveal the Slit keeper. Look for both crossings on the field map."}
const FOLD_PASSAGE_COMPANY={"lyra":Vector2i(24,11),"oren":Vector2i(24,12),"sera":Vector2i(24,13),"ivo":Vector2i(24,14)}
const FOLIO_FORK={"id":"folio_forked_ink","title":"One stroke left","chapter":1,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","evacuation","tactical_rewind"],
 "rules":"The Last Margin · Oren stands on a scrap of dry paper. The well holds enough ink for one road.",
 "steps":"Select Oren and inspect both strokes. Paint south to reveal the Margin bow for two turns, or paint north into the trees. Recall the phase to try the other route."}
const FOLIO_FORK_COMPANY={"lyra":Vector2i(24,7),"oren":Vector2i(27,6),"sera":Vector2i(24,6),"ivo":Vector2i(23,6)}
const FOLIO_TIDE={"id":"folio_ink_tide","title":"Before the ink rises","chapter":1,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","evacuation","flood_surges","tactical_rewind"],
 "rules":"The Last Margin · Ink will spill over the marked northern landings at the end of this enemy phase.",
 "steps":"Select Sera at the blotting fold and finish her action to stop the tide. Recall the phase and leave it open to see the ink hit the exposed company."}
const TIDE_COMPANY={"lyra":Vector2i(12,7),"oren":Vector2i(16,7),"sera":Vector2i(12,6),"ivo":Vector2i(17,8)}
const FOLIO_SEAL={"id":"folio_ink_seal","title":"A print that holds your boots","chapter":1,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","engineering","evacuation","ink_seals"],
 "rules":"The Last Margin · Oren is one step west of the printer’s seal. The Black nib guard is one step east.",
 "steps":"End the player phase where Oren stands to draw the guard onto the seal. Restart the setup and move Oren one tile east first to see the ink bind him instead."}
const SEAL_COMPANY={"lyra":Vector2i(8,10),"oren":Vector2i(9,10),"sera":Vector2i(8,11),"ivo":Vector2i(7,10)}
const FOLIO_ENDPAPER={"id":"folio_endpaper","title":"A way through the endpaper","chapter":1,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","evacuation","tactical_rewind"],
 "rules":"The Last Margin · Oren is at the endpaper well. The bend will light the far bank, where the Paper shearer has arrived.",
 "steps":"Select Oren and preview Draw an ink road. Paint the bend, defeat the Paper shearer and finish an action on the inscription at the landing. After evacuation, look for Unstitched seam in Positions."}
const ENDPAPER_COMPANY={"lyra":Vector2i(23,20),"oren":Vector2i(24,21),"sera":Vector2i(22,21),"ivo":Vector2i(23,22)}
const FOLIO_COVER={"id":"folio_unbound_cover","title":"One road through the cover","chapter":2,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","scouting_reports","engineering","tactical_rewind"],
 "rules":"The Unbound Cover · Oren has reached the north well. Lyra is at the south well. Both draw from one charge of copper ink.",
 "steps":"Draw with Oren to reveal the Copper watch. End the phase to see the far bank go dark while the road stays open. Send Sera across to scout it again, or restart to try Lyra’s steadier south road."}
const COVER_COMPANY={"lyra":Vector2i(13,16),"oren":Vector2i(13,7),"sera":Vector2i(11,7),"ivo":Vector2i(12,15)}
const FOLIO_SEAM={"id":"folio_endpaper_seam","title":"Leave a thread loose","chapter":2,"stage":"camp",
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","engineering","tactical_rewind"],
 "rules":"The Unbound Cover · The company copied the note on the endpaper. One thread is loose above the middle bank.",
 "steps":"Open Positions and choose Unstitched seam. The last two allies start near the loose-leaf well. Send Sera to paint the next road while Lyra and Oren hold the west bank."}
const FOLIO_PAIRED_DOOR={"id":"folio_paired_door","title":"A brush on each side","chapter":2,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","scouting_reports","engineering","tactical_rewind"],
 "rules":"The Unbound Cover · The company took the south copper road. Oren is at the brush behind the folded wall.",
 "steps":"Select Oren and preview Draw a door. The shortcut opens for both armies and reveals the Compositor. Send Lyra through to see the doorway in combat. A Mothlight counter can heal the Compositor. Recall the phase to close the fold and try again."}
const PAIRED_DOOR_COMPANY={"lyra":Vector2i(21,12),"oren":Vector2i(22,12),"sera":Vector2i(21,13),"ivo":Vector2i(23,13)}
const FOLIO_PROOF={"id":"folio_printers_proof","title":"A sheet for the window","chapter":2,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","scouting_reports","engineering","surrender","convoy","tactical_rewind"],
 "rules":"The Unbound Cover · Lyra stands beside the wounded Compositor. Oren can join her from the south. Sera has crossed the painted roads.",
 "steps":"Move Oren one square north to offer terms. Grant safe conduct or impound her folio. Sera can shoot the Binder across the yard to reach the ending. Recall the phase before the final shot to try the other terms."}
const PROOF_COMPANY={"lyra":Vector2i(23,8),"oren":Vector2i(24,10),"sera":Vector2i(33,9),"ivo":Vector2i(23,9)}
const PROOF_COMPOSITOR=Vector2i(24,8)
const PROOF_BINDER=Vector2i(35,9)
const PROOF_ROADS=["cover_south_well","clasp_well","compositor_door"]
const FOLIO_RUBBING={"id":"folio_rubbing","title":"The road under the rubbing","chapter":2,
 "permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","scouting_reports","engineering","tactical_rewind"],
 "rules":"The Unbound Cover · The south copper road is open. Ivo stands on the scribe’s rubbing.",
 "steps":"Have Ivo wait to read the rubbing. Move Oren one square east to the well it reveals and paint the sheltered road. End the phase to see the Yard watcher leave the light. Recall before ending the phase to hide the well again."}
const RUBBING_COMPANY={"lyra":Vector2i(20,13),"oren":Vector2i(25,13),"sera":Vector2i(24,12),"ivo":Vector2i(23,12)}
const MILL_GUARD_COMPANY={"lyra":Vector2i(6,6),"recruit_meret":Vector2i(7,6),"recruit_tem":Vector2i(7,7),"recruit_sable":Vector2i(11,13)}
const FAR_GUARD_COMPANY={"lyra":Vector2i(6,6),"recruit_meret":Vector2i(7,5),"recruit_sable":Vector2i(10,2)}
const MILL_INTERPOSE_COMPANY={"lyra":Vector2i(7,18),"recruit_meret":Vector2i(8,18),"recruit_tem":Vector2i(11,13),"recruit_sable":Vector2i(11,14)}
const NEEDLE_SCOUTS={"lyra":Vector2i(6,4),"oren":Vector2i(7,2),"sera":Vector2i(6,2),"ivo":Vector2i(6,3)}
const RUNA_COMPANY={"lyra":Vector2i(13,14),"recruit_tem":Vector2i(11,14),"recruit_sable":Vector2i(12,13),"recruit_meret":Vector2i(14,14)}
const BENT_CHEST_SETUPS=["bent_east_warrants","bent_retry_raids","bent_slip_through","bent_recover_chest"]

const SETUPS=[
 {"id":"valley_abbey_horn","title":"The call from the abbey","chapter":11,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign"],"rules":"The companies have split across the Valley War Table. The Northern road lancers will arrive this enemy phase.","steps":"Have Bram wait at the Abbey horn to recall the lancers. Sera has a three-tile shot at the Causeway bow, and Oren can reach the harbor pilots for their route into the Sun Engine."},
 {"id":"council_terraces","title":"Both sides of the warrant","chapter":25,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","tactical_rewind"],"rules":"Six allies are spread across the 42 × 28 council chart. Lyra is by the granary, Jory is by the mill, and Arden is one stair below the bell.","steps":"Move Jory one tile east and secure the order to stop the Southern levy and close the mill bridge. Linnet still has the copper crossing to the east. Use Phase recall and send Lyra north to the granary to stop the Ash road riders and keep the mill bridge open."},
 {"id":"council_pilots_ferry","title":"The names on the boat","chapter":25,"permadeath":false,"action_saves":true,"death_door":true,"flags":["field_ferries","tactical_rewind"],"rules":"The Lantern Quay pilots brought their boat to the south berth after the company delivered the manifest. Jory is waiting at the ropes.","steps":"Select Jory to see the route and cross on the pilots’ ferry. The boat stays at the north berth. Sable can move onto the south berth and call it back, or use Phase recall to restore the crossing."},
 {"id":"council_stolen_towpath","title":"The riders below the mill","chapter":25,"permadeath":false,"action_saves":true,"death_door":true,"flags":["field_ferries","hard_campaign","reserve_pause","tactical_rewind"],"rules":"The Ward stole the counterproof. The outriders are following its towpath to the south bank this enemy phase. The ferry is waiting at the mill stream.","steps":"Inspect the approach marks east of Sable. Send Jory across on the ferry or keep him beside her. Use Phase recall before ending the phase to compare the two positions."},
 {"id":"council_north_saddle","title":"The road Kes brought back","chapter":25,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","tactical_rewind"],"rules":"Kes reached the bindery in the Drowned Archive. His letters led him to a sheltered track west of the abbey standard.","steps":"Open Positions and turn on North saddle. Swap any ally into slots five and six. Apply the formation and deploy to send those slots ahead on the abbey road."},
 {"id":"council_abbey_medicine","title":"Two bottles before the bell","chapter":25,"permadeath":false,"action_saves":true,"death_door":true,"flags":["supply_raids","tactical_rewind"],"rules":"Meret has reached the abbey road. Her tonic bag is empty and the North signal company is close enough to seize the medicine this phase.","steps":"Move Meret one tile east and finish her action to secure the medicine. Start the setup again and end the phase with the post empty to see the raid."},
 {"id":"council_infirmary_order","title":"The nurse’s second list","chapter":25,"permadeath":false,"action_saves":true,"death_door":true,"flags":["supply_raids","tactical_rewind"],"rules":"The infirmary ledger delays the Abbey medicine raid until enemy phase five. Meret’s tonic bag is empty.","steps":"Inspect the supply post one tile east of Meret to read the new phase. Leave the crate for one phase to see the North signal company hold off. Then send Meret to secure it."},
 {"id":"council_two_approaches","title":"Two ways into the council","chapter":25,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","field_ferries","tactical_rewind"],"rules":"Kes and the Lantern Quay pilots found two routes onto the Council War Table. The mill garrison watches the pilots’ landing, and the signal company holds the abbey road.","steps":"Open Positions. Compare Main road, North saddle and Pilots’ landing. Switch on All enemy reach to inspect slots five and six before you apply and deploy."},
 {"id":"aqueduct_guide_stair","title":"The guides’ two crossings","chapter":7,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","flood_surges","engineering","high_ground","reserve_pause","tactical_rewind"],"rules":"The guides brought their copy of the order to the aqueduct. They laid a bridge across the tailrace and opened the cistern stair. The lower walk floods after enemy phase three.","steps":"In Positions, turn on Cistern stair. Select Petra or Sera to check the tally and the Cistern watch’s reach. The guide bridge lies south of the stair. Send one ally toward the sluice from the west."},
 {"id":"aqueduct_sluice","title":"Turn the old sluice","chapter":7,"permadeath":false,"action_saves":true,"death_door":true,"flags":["flood_surges"],"rules":"High water is due after this enemy phase. Lyra and Petra are on the marked lower walk. Bram is two tiles from the sluice.","steps":"Have Bram finish an action on the upper sluice at (7, 1). Watch the warning markers clear. Restart the setup and end the phase without reaching the control to see the surge."},
 {"id":"aqueduct_cistern","title":"The cistern above the water","chapter":7,"permadeath":false,"action_saves":true,"death_door":true,"flags":["flood_surges"],"rules":"Petra stands on the low southern bridge. The surge arrives after this enemy phase. Sera is on the dry gallery.","steps":"Have Bram turn the upper sluice to protect Petra, or end the phase and compare Petra’s and Sera’s HP. Have Sera finish an action at the cistern tally to recover the old gatekeeper’s list."},
 {"id":"aqueduct_tailrace","title":"Hours marked on the gauge","chapter":7,"permadeath":false,"action_saves":true,"death_door":true,"flags":["flood_surges","hard_campaign"],"rules":"The guides left boards across the tailrace. Petra is on the lower paving when the water starts to rise. Bram is beside the upper sluice.","steps":"Send Lyra across the guide bridge. Move Sera to the inspection stage and challenge the keeper or secure the gauge. Compare the surge with Bram at the sluice and with the gate left closed."},
 {"id":"aqueduct_overflow","title":"Two decks on one chain","chapter":7,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","flood_surges","tactical_rewind"],"rules":"Petra is at the overflow winch. Lyra stands on the east deck, which rises when the shorter span lowers. High water is due this phase.","steps":"Move Lyra to dry paving before using the winch. Send Sera over the new span. Have Bram wait at the upper sluice, or end the phase with Sera on the marked landing to see the surge."},
 {"id":"starfall_accounts","title":"The hours the mills lost","chapter":8,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","engineering","siege_bells","reserve_pause","tactical_rewind"],"rules":"The inspection gauge and basin ledger give Noor two ways into Starfall. The Lens stair reaches the east grille. The Millers’ road leads to the post-house. The Outer stair relief arrives on enemy phase three.","steps":"Open Positions and compare both routes. On the Lens stair, have Galen raise the grille and Noor read the mirror log. On the Millers’ road, open the dispatch gate and watch for the post-house bow."},
 {"id":"starfall_bell","title":"The bell behind the telescope","chapter":8,"permadeath":false,"action_saves":true,"death_door":true,"flags":["siege_bells"],"rules":"Noor’s group has reached Starfall’s east balcony. The calibration bell can hit Sen across the chamber wall.","steps":"Move Noor onto the calibration bell. Open its command and ring for Sen. Check the damage forecast and remaining charge, then read the recovered ledger."},
 {"id":"starfall_apprentice_stair","title":"Two empty beds at Starfall","chapter":8,"permadeath":false,"action_saves":true,"death_door":true,"flags":["field_talks","tactical_rewind"],"rules":"Galen and Noor stand together in the court, within reach of a wounded Astrologer Sen.","steps":"Select Galen and choose Talk to Noor. Then attack Sen two tiles north with Noor. After victory, open Positions at Reddeep and choose Apprentices’ stair to send the last two slots to the catwalk."},
 {"id":"starfall_east_grille","title":"The nights the mirror stayed warm","chapter":8,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","hard_campaign"],"rules":"The Far gauge led Noor to the east galleries. Galen is one tile west of the grille control. The outer relief enters from the gardens this phase.","steps":"Have Galen wait at the control. Send Noor through the raised grille to read the log or challenge the terrace archer. End the phase to see the gardens' relief march in."},
 {"id":"starfall_dispatch","title":"The post beneath the terrace","chapter":8,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","hard_campaign","tactical_rewind"],"rules":"Galen is at the dispatch gate. Two guards cover the post-house register. Noor is on the lower approach.","steps":"Have Galen wait at the gate, then move Sera into the opening. Or take Noor along the lower path. Finish an action at the dispatch register before defeating Sen. Phase Recall returns the gate and register to their opening state."},
 {"id":"reddeep_post_road","title":"Letters under the bell","chapter":9,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","civilians","steam_vents","engineering","engine_anchors","reserve_pause","tactical_rewind"],"rules":"The dispatch register opens the Post road. Noor and Galen found the Apprentices’ stair. The mirror log buys two turns before the first steam burst and adds footboards across the slag.","steps":"Compare both routes in Positions. Send Hale up the stair to cut the feed, or take the Post road to muffle the shift bell before the Slag-yard patrol arrives. Keep an ally near the vent crew."},
 {"id":"reddeep_quench","title":"The last shift at Reddeep","chapter":9,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians"],"rules":"The quench workers have started down the service road. The Shift bailiff reaches them this enemy phase.","steps":"Have Bram wait beside the workers on the quench walk. Follow them to the lower refuge. Replay and end the phase before moving Bram to see the detention."},
 {"id":"reddeep_washhouse","title":"Take the workers to the washhouse","chapter":9,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","engineering","tactical_rewind"],"rules":"The vent crew is beside the ash lane. The washhouse shutter is down, so the only way east runs through the north yard.","steps":"Move Hale one tile south and secure the shutter chain. Select Lyra and guide the vent crew to the washhouse. Keep an ally nearby to cover the six-tile crossing. Use Phase recall to try the western shelter from the same position."},
 {"id":"reddeep_steam","title":"Before the quench bell","chapter":9,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","steam_vents","tactical_rewind","reserve_pause"],"rules":"The catwalk vents burst after this enemy phase. The Shift bailiff assembles on the service road. Hale is guarding the workers’ route.","steps":"Move Lyra one tile east and wait at the quench relief valve. Or replay and end the phase to see which fighters take the burst. Keep someone near the quench workers while the Shift bailiff is around."},
 {"id":"reddeep_armory","title":"Three knocks at Reddeep","chapter":9,"permadeath":false,"action_saves":true,"death_door":true,"flags":["convoy","field_armories","tactical_rewind"],"rules":"The smelters keep a private chest beside the north lane. The watch is already on the road.","steps":"Move Hale one tile south and wait at the smelters’ pay plate. Read the clue, then send Lyra to the revealed armory. Visit it to buy one item for two ingots. Use Phase Recall to return to the unopened chest."},
 {"id":"reddeep_buried_cache","title":"The shift’s buried pay","chapter":9,"permadeath":false,"action_saves":true,"death_door":true,"flags":["treasure","forging","tactical_rewind"],"rules":"The lower yard holds the shift’s pay. There is no chest marker. A chalk mark on the loading post tells you where to search.","steps":"Move Hale one tile south and wait to read the chalk mark. Try Search ground from Lyra’s square, or use Nell’s wider search from one tile north of the buried pay. Recall the phase to compare both routes."},
 {"id":"reddeep_wage_ledger","title":"The names in the ash","chapter":10,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["treasure","fog","fog_walls","hard_campaign","tactical_rewind"],"rules":"The company brought the wage sheet out of Reddeep. A palace porter has offered to lead two allies to the garden side of the moat.","steps":"Open Positions and choose Gardeners’ walk. Hale and Sera are in the last two slots. Apply and deploy. In The Roads Between, send Sera one tile south to use the garden reflector."},
 {"id":"reddeep_vent_crew","title":"The second whistle","chapter":9,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","hard_campaign"],"rules":"The crew laid the boards on Hale’s signal. The Slag-yard patrol comes in this enemy phase unless someone muffles the clapper. The quench workers are still moving to a separate refuge.","steps":"Have Bram ride across the boards and Lyra muffle the clapper. Sera can reach the Intake watch with a three-tile shot. Cover the crews as they move to shelter."},
 {"id":"crown_west_road","title":"The cooks’ false orders","chapter":10,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","fog","fog_walls","engineering","civilians","reserve_pause","tactical_rewind"],"rules":"The vent crew reached the west shelter. The cooks lit the scullery lamp and sent the palace relief to the west road. The quench workers laid the service planks.","steps":"Choose Gardeners’ walk in Positions. Look for the amber triangle west of Hale. Compare it with the main road, then send Sera across the service moat."},
 {"id":"crown_coal_cart","title":"The last coal wagon","chapter":10,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","fog","fog_walls","engineering","civilians","reserve_pause","tactical_rewind"],"rules":"The vent crew reached the washhouse. Their coal wagon gets two allies into the kitchen court. The palace relief still takes the east stair. The quench workers laid the service planks.","steps":"Choose Coal cart lane in Positions. Send Hale to raise the scullery shutter and Sera to light the lamp. Compare the larder approach with The cooks’ false orders."},
 {"id":"crown_service_moat","title":"The bridge the workers built","chapter":10,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians"],"rules":"The quench workers reached shelter at Reddeep and laid planks across the palace moat. Sera is on the garden bank, within reach of the new crossing.","steps":"Send Sera across to the service court. Inspect the Moat watch’s Longbow before committing to the fight."},
 {"id":"crown_night_larder","title":"A room above the kitchen","chapter":10,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","hard_campaign","fog","fog_walls","reserve_pause","tactical_rewind"],"rules":"The vent crew’s warning reached the cooks. Rhea is by the scullery release and Lyra needs tonics. In The Roads Between, the cooks’ lamp reveals the larder guard and their decoy sends the relief to the west road.","steps":"Have Rhea open the shutter. Move Lyra through and take tonics from the larder. End the phase to see the relief arrive near Elian on the west road in The Roads Between."},
 {"id":"crown_reflector","title":"A light the gate can see","chapter":10,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","tactical_rewind","scouting_reports"],"rules":"The quench workers laid their bridge and trained the garden lantern on the moat. Rhea is at the reflector.","steps":"Select Rhea. Hover over Light the palace gate to see where fog will lift or return. Turn the reflector to reveal the guard, then recall the phase to put the beam back over the bridge."},
 {"id":"crown_ash_stair","title":"Rhea’s name in the book","chapter":10,"permadeath":false,"action_saves":true,"death_door":true,"flags":["field_talks","tactical_rewind"],"rules":"The company has reached the stable arch. Lyra and Sera are at the main gate. The wounded Regent’s Guard still holds the standard.","steps":"Move Elian two tiles east to the marked arch and talk to Rhea. Have Lyra defeat the guard and send Sera to the standard. At the Sun Engine, use Positions to start two allies at the foot of the Ash stair."},
 {"id":"sun_two_stairs","title":"The last two needles","chapter":12,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","steam_vents","engine_anchors","reserve_pause","tactical_rewind"],"rules":"Hale cut the furnace feed. The cooks laid a bridge and the larder guard sent the Boiler relief to the south rail. Two anchors still feed Vael.","steps":"Compare the stairs in Positions. From the Bakehouse stair, have Noor release the gallery anchor. From the Ash stair, have Rhea sound the evacuation before the Anchor detail arrives."},
 {"id":"sun_ring_drainage","title":"The signal beneath the engine","chapter":12,"permadeath":false,"action_saves":true,"death_door":true,"flags":[],"rules":"Rhea has reached the lower ring. An Anchor detail will arrive across the condenser bridge this enemy phase unless the drainage signal recalls it.","steps":"Have Rhea wait at the signal and read the standing order. Replay and end the phase without turning it to see the detail enter from the condenser court."},
 {"id":"sun_engine_anchors","title":"Cut the engine’s feed","chapter":12,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engine_anchors","tactical_rewind"],"rules":"The furnace feed from Reddeep is still live. The other two anchors are inside the Sun Engine, where Rhea and Oren are ready at the collars.","steps":"Have Lyra inspect Vael’s counter first. Cancel the forecast. Release either of the other two anchors, then compare the same forecast. Use Phase recall to restore the feed and repeat."},
 {"id":"sun_service_steam","title":"Wait for the white needle","chapter":12,"permadeath":false,"action_saves":true,"death_door":true,"flags":["steam_vents","hard_campaign"],"rules":"The cooks left a bridge across the service channel. Rhea and the Boiler sentinel stand over grates that will discharge this phase.","steps":"Send Oren across the bridge and have him turn the bleeder wheel. Replay and end the phase with the wheel untouched to see the steam. Noor can trade ranged attacks with the sentinel."},
 {"id":"lowwater_allied_reserve","title":"Sable’s boat","chapter":13,"permadeath":true,"action_saves":true,"death_door":true,"flags":["ally_reserves","tactical_rewind"],"rules":"Sable waits downriver. Oren stands at the ferry painter, with the landing one tile to the east.","steps":"Have Oren wait to cut the ferry painter. Once the boat is free, end the phase. Keep the marked landing clear for Sable."},
 {"id":"lowwater_levee","title":"The riders at the lower levee","chapter":13,"permadeath":false,"action_saves":true,"death_door":true,"flags":["flood_surges"],"rules":"Oren is at the western end of the levee bridge. A mounted patrol arrives on the eastern end this phase, and high water will hit the marked boards.","steps":"Have Sable read the west bank roll. Inspect the bridge and finish the phase to see where the patrol crosses."},
 {"id":"lowwater_enemy_gear","title":"The hook from the flood","chapter":13,"permadeath":false,"action_saves":true,"death_door":true,"flags":["convoy","enemy_gear","staff_arts","tactical_rewind"],"rules":"Lyra holds the landing for the final phase. The wounded Dike raider has a Tether staff packed in his baggage. Sable is one tile away.","steps":"Inspect the raider or forecast Sable’s attack. Defeat him and hold the landing. Take the staff from the convoy at Needle Weir and give it to a Warden."},
 {"id":"lowwater_steal_baggage","title":"The raider’s spare","chapter":13,"permadeath":false,"action_saves":true,"death_door":true,"flags":["convoy","enemy_gear","treasure","baggage_theft","staff_arts","tactical_rewind"],"rules":"Nell is beside the Dike raider. His baggage holds a Tether staff. Ivo can move next to her and take it in trade.","steps":"Select Nell and choose Take Tether staff. Move Ivo next to Nell to trade for it, or hold the landing and trade at the next council. Phase Recall returns the spare to the raider."},
 {"id":"lowwater_pump_yard","title":"Names under the lids","chapter":13,"permadeath":false,"action_saves":true,"death_door":true,"flags":["flood_surges","supply_raids","hard_campaign"],"rules":"Lyra holds the landing. Oren is by the marsh bridge as the water rises. Sable can reach the pump-yard provisions before this phase’s raiders arrive.","steps":"Move Sable to the jars and have her wait. Check how much of the bridge Oren can reach before the flood. Replay and end the phase with the jars untouched to see the raid."},
 {"id":"needle_tailrace","title":"The lockkeeper’s old key","chapter":14,"permadeath":false,"action_saves":true,"death_door":true,"flags":["barriers"],"rules":"Mara and Sera have crossed Needle Weir’s lower bridge. The tailrace grate still blocks the service road to the lower wheel.","steps":"Have Mara cut the grate and Sera finish it from two tiles away. Move Sable through the gap to find Ada’s old key."},
 {"id":"needle_lockhouses","title":"The ferry book under his coat","chapter":14,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","hard_campaign"],"rules":"Neri has crossed the plank the lock tender put down for him. A bailiff is approaching the shelter. The assessment riders are still waiting on an order.","steps":"Move Sable within one tile of Neri to shield him from detention. Send Bram to the receipt desk and have him wait before enemy phase six."},
 {"id":"needle_catwalk_fog","title":"A lantern on the catwalk","chapter":14,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","scouting_reports","tactical_rewind"],"rules":"Needle Weir · Oren is beside the shutter. A bow covers the boards across the water.","steps":"Have Oren wait at the shutter to light the catwalk and reveal the marksman. Compare Sera’s hand lantern or recall the phase to try the crossing in fog."},
 {"id":"needle_nightfall","title":"Before the water goes dark","chapter":14,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","nightfall","scouting_reports","tactical_rewind"],"rules":"The Needle Weir catwalk is still in daylight. Oren has reached its only shutter lamp.","steps":"Review Nightfall next turn to find the ground scouts will lose. End the phase with the shutter closed, or have Oren wait first to light the boards."},
 {"id":"bent_carters_yard","title":"Neri’s ribbon on the wicket","chapter":15,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","supply_raids","hard_campaign","tactical_rewind"],"rules":"Neri reached the lockhouse with Ada’s ferry book. A carter let him through the wicket behind the flour shed. Sable and Meret are in slots five and six.","steps":"Open Positions and choose Carters’ yard. Have Sable secure the flour shed while Meret moves beside Kit. Keep the rest of the company on the main toll road."},
 {"id":"bent_drovers_cut","title":"The last ones through the fold","chapter":15,"permadeath":true,"action_saves":true,"death_door":true,"flags":["evacuation"],"rules":"Lyra and Oren left by the original roads. Ivo is wounded beside the drovers’ cut. Sable is the last ally on her feet.","steps":"Have Sable rescue Ivo. End the phase, move Sable onto the southern exit and withdraw with him. Read the arrival at the kiln."},
 {"id":"bent_emergency_evacuation","title":"One more trip to the fold","chapter":15,"permadeath":true,"action_saves":true,"death_door":true,"flags":["evacuation","emergency_evacuation","death_legacies","reset_pressure","hard_campaign","tactical_rewind"],"rules":"Sable is at the drovers’ cut. The others have left, and Ivo is down between her and the Southfold guard.","steps":"Select Sable and review the withdrawal. Leave now and accept Ivo’s loss, or return north one tile to carry him back. Keeping the gate open gives the guard another enemy phase."},
 {"id":"bent_east_warrants","title":"Names scraped from the wax","chapter":15,"permadeath":false,"action_saves":true,"death_door":true,"flags":["treasure","chest_raids","forecast_rain","hard_campaign"],"rules":"Needle Weir’s receipts got the plank lowered. Nell is at the west end. The porter has orders to carry away the chest on phase four.","steps":"Cross the plank with Nell and pick the chest. Sera can fight the bridge bow from three tiles away. Replay and leave the warrants to see the porter make for the wagon exit."},
 {"id":"bent_retry_raids","title":"The porter left early","chapter":15,"permadeath":false,"action_saves":true,"death_door":true,"flags":["treasure","chest_raids","supply_raids","reset_pressure","tactical_rewind"],"rules":"On the second attempt, the porter is already beside the warrants. His raid starts on enemy phase three. The Foraging gang still needs to arrive before taking the flour.","steps":"Use Nell to pick the chest this turn, or end the phase and watch the porter take it. Recall the phase to compare. Names scraped from the wax stages the original phase-four chest order."},
 {"id":"bent_slip_through","title":"Past the Toll Guard","chapter":15,"permadeath":false,"action_saves":true,"death_door":false,"flags":["treasure","chest_raids","reset_pressure","slip_through","tactical_rewind"],"rules":"The Southfold guard holds the high bridge. The porter is beside the east toll chest and has orders to take it this phase.","steps":"Select Nell at the bridge. Choose open ground beside the chest and follow the gold tile past the guard. Pick the chest before ending the phase."},
 {"id":"bent_recover_chest","title":"Catch the toll porter","chapter":15,"permadeath":false,"action_saves":true,"death_door":true,"flags":["treasure","chest_raids","tactical_rewind","durability"],"rules":"The toll porter has the east road warrants. He wants to escape with them down the wagon road.","steps":"Select Nell beside the porter and choose Recover chest. She is faster than him and can take the warrants without spending a weapon use. Recall the phase to compare taking the chest with attacking him."},
 {"id":"bent_tonic_theft","title":"A hand in the medicine pouch","chapter":15,"permadeath":false,"action_saves":true,"death_door":true,"flags":["treasure","enemy_tonic_theft","tactical_rewind"],"rules":"The Southfold guard is faster than Oren. Nell has room for a tonic and is faster than the guard.","steps":"End the phase to let the guard steal from Oren. Move Nell next to the guard and choose Steal tonic before the guard drinks it."},
 {"id":"bent_skirmisher","title":"A javelin on the wagon road","chapter":15,"permadeath":false,"action_saves":true,"death_door":true,"flags":["enemy_canto","class_terrain","status_staves","tactical_rewind"],"rules":"The Wagon outrider can throw and spend the rest of his move to get beyond the company’s weapons. Meret carries a Vigil staff.","steps":"End the player phase to see the outrider attack and ride away. Try again with Enemy mounted retreat off. You can also advance Meret and use Freeze to keep the outrider on his square."},
 {"id":"archive_plate_vault","title":"Under the new ink","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":[],"rules":"The East watch brought the vault key from Charter Steps. Tem and the company have reached the lowered gangway. The permanent crossing is farther down the aisle.","steps":"Send Tem across the gangway and three tiles down the east bank. His bow reaches the Plate vault examiner from there."},
 {"id":"archive_indoor_riders","title":"Leave the horses at the intake","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["indoor_dismount","dismount","canto","tactical_rewind"],"rules":"The company left its horses above the Archive steps. Bram, Una and Jory fight on foot inside the galleries.","steps":"Select Bram and attack the reader one tile west. Inspect his movement and the return to the map. Turn Indoor dismount off under Options to try the same route mounted."},
 {"id":"archive_bindery_punt","title":"A boat above the broken bridge","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["barriers","field_ferries","fog","tactical_rewind"],"rules":"The man from the petitioners’ slate has left his punt at the lower intake. The Low stair sweep is waiting in the fog. Mara has reached the empty service bridge.","steps":"Have Mara strike the service bridge to cut it. Select Sable at the west berth. Point to Cross on the bindery punt to preview sight from the other bank, then take the boat. Recall the phase to restore the deck and the west mooring."},
 {"id":"archive_service_surge","title":"The fourth bell under the Archive","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["flood_surges","fog","tactical_rewind"],"rules":"High water will cross the service road after this enemy phase. Lyra and Sable are on the marked approaches. The millstone crossing farther south is dry.","steps":"End the phase to see who the water moves. Run the setup again and move both fighters south, off the warning marks, to keep their footing."},
 {"id":"archive_counterproof","title":"The river under the copper","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["barriers","treasure","chest_raids","hard_campaign"],"rules":"The original type is safe. The Copper courier can reach the proof case this phase. Mara has a throwing axe, and Nell is beside the partition.","steps":"Breach the stack partition with Mara. Move Nell through the opening and pick the case. Replay and give the courier time to take it and run for the east doors."},
 {"id":"archive_infirmary","title":"The second list","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","treasure","chest_raids","status_staves","durability","tactical_rewind"],"rules":"Nell has come up the Readers’ stair. The Stack infirmarian arrives with a Wane staff this phase. The copper courier takes the case next phase.","steps":"Move Nell one square east and have her wait at the ledger to turn the infirmarian back. Leave her one tile short and end the phase to see Wither. For a third route, send her south to pick the copper case before the courier."},
 {"id":"archive_readers_stair","title":"The stair the readers kept","chapter":24,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","barriers","treasure","chest_raids","hard_campaign","tactical_rewind"],"rules":"Anwen reached shelter at Charter Steps. Her stair brings two allies behind the stack partition while the company crosses the main intake.","steps":"Open Positions, choose Readers’ stair, and apply the formation. Nell and Tem are in slots five and six. Move Nell beside the copper case and pick it before the courier takes it on enemy phase five."},
 {"id":"archive_anwen","title":"The receipt from the pen","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","civilians","tactical_rewind"],"rules":"The Ward took Anwen at Charter Steps. Sable has reached her pen at the plate vault. Tem has a clear shot at the wounded examiner.","steps":"Shoot the examiner with Tem, then use Free Anwen with Sable. Cover the aisle as Anwen walks to the bindery stair at (13, 20). Keep Brann alive until she reaches shelter or the battle will end before she can testify."},
 {"id":"archive_marta","title":"The hour beside the reading","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","civilians","hard_campaign","tactical_rewind"],"rules":"Marta was detained at Pale Weir. Sable is one step south of the east intake pen. The printers can shelter Marta three tiles north.","steps":"Move Sable north and choose Free Marta. The Copper courier can reach Tem’s starting tile, so pull him back toward Linnet before ending the phase. Hold the aisle for three phases while Marta walks to the printers."},
 {"id":"archive_shutters","title":"Light below the flood line","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","tactical_rewind"],"rules":"The gallery and the plate vault are dark. Arden has reached the upper shutter. Linnet is across the first intake near the low lamp, and Sable is on the opposite bank.","steps":"Move Arden east and have him wait at the gallery lamp to uncover the bowman. Move Linnet south and wait to reveal the vault examiner. Sable can cross the service bridge to join Linnet."},
 {"id":"archive_shutter_watch","title":"Keep a hand on the shutter","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","contested_signals","tactical_rewind"],"rules":"Sable is holding the open vault shutter. The Low stair sweep is beside it. The lamp lights the examiner’s approach and the dry steps to the plates.","steps":"End the phase with Sable in place to hold the light. To see the fog return, take her back across the service bridge and end the phase. Clear the shutter and finish an allied action there to reopen it."},
 {"id":"archive_two_fronts","title":"Two fronts at the Archive","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","fog_walls","tactical_rewind"],"rules":"Arden has reached Brann in the gallery, and Tem faces the examiner from the vault bridge. Both commanders are wounded.","steps":"Press G to move between the commanders in sight. Have Arden strike Brann and Tem shoot the examiner. Try either order and see when the Archive falls."},
 {"id":"archive_cut_bridge","title":"Boards in the intake","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["barriers","tactical_rewind"],"rules":"Mara is at the west end of the service bridge. Tem is still on the boards, and the Plate vault examiner is on the east bank.","steps":"Move Tem west and finish his action. Have Mara strike the service bridge. The examiner must go around by the south crossing. Use phase recall to try holding the service bridge instead."},
 {"id":"archive_covered_retreat","title":"Last off the service bridge","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["barriers","covered_retreat","tactical_rewind"],"rules":"Arden is carrying Tem and has already spent his action. Sable holds the west end of the service bridge. Mara is ready to cut it when the company is clear.","steps":"Select Sable, open Assist an ally, and choose Covering withdrawal for Arden. After both step back, strike the service bridge with Mara’s throwing axe."},
 {"id":"archive_lamp_refuge","title":"One door for Kes","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","civilians","tactical_rewind"],"rules":"Sable is with Kes and the baby. The lamp room is one step south of Kes. The bindery is across the west aisle, where he can dry the forwarding letters.","steps":"Select Sable and choose Guide to the lamp room. End the phase to see him shelter. Use Phase recall to let him continue to the bindery and preserve the north-saddle lead."},
 {"id":"council_countermarch","title":"The flag above the rail","chapter":25,"permadeath":false,"action_saves":true,"death_door":true,"flags":["tactical_rewind"],"rules":"Vey is still guarding the paved road. Lyra is one step from the council standard and Sable has yet to take the abbey flag.","steps":"Move Lyra one square north onto the council standard, then end the phase. Vey heads for the steps, leaving the road that Jory needs. Replay and leave the flag empty to see her hold position."},
 {"id":"council_ceasefire","title":"The roll at the rail","chapter":25,"permadeath":false,"action_saves":true,"death_door":true,"flags":["surrender","tactical_rewind","hard_campaign"],"rules":"The muster roll reached the council. Lyra and Sable hold the standards. Jory stands beside Vey on the paved road.","steps":"Select Jory and offer Vey a ceasefire. She leaves the field alive. End the phase to hold both flags while the capital relief arrives, or recall the phase to compare Vey's counterattack."},
 {"id":"steps_local_watch","title":"The Lamplighters’ watch","chapter":23,"permadeath":false,"action_saves":true,"death_door":true,"flags":["local_watch","local_companies","tactical_rewind"],"rules":"The oil book brought the West Ridge Lamplighters to the western banner. The Upper stair guard is just beyond their bow range.","steps":"Inspect the green unit. End the player phase to see it step up and shoot. When it leaves the banner, send a company recruit to cover the post."},
 {"id":"steps_clerks_entrance","title":"Leave three lines","chapter":23,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","field_talks","tactical_rewind"],"rules":"Tem and Arden took the old mill order to the clerk. He has offered a side entrance near the watch roll. The two flags still need a company on the west stairs.","steps":"Open Positions and compare the main road with Clerk’s entrance. Put Arden and Tem in the last two slots. Deploy and have Tem cover the lane while Arden signs the watch roll before the west company holds both flags."},
 {"id":"steps_registry_lane","title":"The blank order","chapter":23,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign"],"rules":"Both flags are up. Arden is on the east registry road, and the Hard reserve will march in when the enemy phase starts.","steps":"Move Arden one tile north to the registry and wait to turn back the reserve before you end the phase. In a fresh copy, end the phase with the order untouched."},
 {"id":"steps_lease_receipts","title":"Two turns on the lower stair","chapter":23,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["tactical_rewind"],"rules":"The signed leases from Mill Gate delay the Watch relief until enemy phase five. The Granite reserve marches on its usual orders.","steps":"Read the arrival time at the war council, then deploy. Inspect the amber approach on the lower street. The relief still comes from that square, two phases later."},
 {"id":"steps_encircle","title":"Three sides of the stair","chapter":23,"permadeath":false,"action_saves":true,"death_door":true,"flags":["encircle","tactical_rewind","durability"],"rules":"Arden has the top of the stair. Sable holds the east landing. Lyra faces the wounded guard from below, with a seal bearer behind her.","steps":"Have Lyra target the Upper stair guard. Compare the ordinary forecast with Encircle, then confirm. If Arden or Sable spends their action first, the formation closes. Phase recall lets you try either approach again."},
 {"id":"steps_lunge","title":"The borrowed stair","chapter":23,"permadeath":false,"action_saves":true,"death_door":true,"flags":["lunge","high_ground","tactical_rewind","durability"],"rules":"The Upper stair guard holds the rise. Sable and Arden are on the east landing. Arden can reach the square that Sable is about to give up.","steps":"Select Sable, target the Upper stair guard one tile west, and choose Lunge. If her strike lands and both survive, she takes the rise and the guard lands beside Arden. Use Phase recall to compare with an ordinary attack."},
 {"id":"steps_find_the_seam","title":"Under the registry shield","chapter":23,"permadeath":false,"action_saves":true,"death_door":true,"flags":["find_the_seam","tactical_rewind"],"rules":"Nell is beside the Registry steward. Find the seam can cut through his armor on a landed ordinary hit.","steps":"Select Nell and target the steward one tile east. Compare the ordinary damage with the Find the seam forecast note. Phase recall preserves the next roll. Restart the setup with another seed to try a different outcome."},
 {"id":"steps_procession_gate","title":"Both names for the lane","chapter":23,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","engineering","staff_arts","durability"],"rules":"Anwen is at the closed gate. Sable is close enough to prevent her detention, and Linnet has one use left on the Latch staff.","steps":"Open the passage from three tiles away with Linnet. Keep Sable by Anwen through the first enemy phase and let the reader reach shelter before taking the standards. At the Archive, look for Readers’ stair under Positions. Replay and move Sable away to see what the bailiff does."},
 {"id":"mill_south_race","title":"The price of iron","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["convoy","field_armories"],"rules":"The company came through the lower race. Jory is standing one tile from the wheel shed, with a levy rider on the far end of the road.","steps":"Move Jory to the armory and trade an ingot for the Rider-stop pike. On his next action, compare it with the Willow lance in the forecast against the levy rider."},
 {"id":"mill_east_lease","title":"A door opened from this side","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","hard_campaign","tactical_rewind"],"rules":"Arden is at the east winch on turn four. Lowering the deck calls the East tally detail a turn early. Jory can reach the posted leases in one move if the deck is down.","steps":"Lower the deck and have Jory wait at the leases to turn the detail back. Or end the phase first and return for the miller’s copy after they march. The lease-road riders are still due on enemy phase five."},
 {"id":"mill_second_wind","title":"Ride for the leases","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","hard_campaign","second_wind","canto","durability","tactical_rewind"],"rules":"Outrider Jory can clear the wounded Mill watch and ride again. The east deck is down and the tally detail arrives this enemy phase.","steps":"Move Jory five tiles east to the winch and attack the Mill watch one tile north. After Second wind, ride across to the leases and wait to stop the tally detail. Use Phase recall and turn the rule off to compare his shorter mounted retreat."},
 {"id":"mill_lamplight","title":"The edge of the lamplight","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["durability","weapon_break","pavise","tactical_rewind"],"rules":"Arden carries the Lamplight blade. At two tiles its edge tests the Mill watch’s resistance. Up close it has the usual sword matchup and must get past his shield.","steps":"Select Arden and target the Mill watch two tiles east. Recall the phase and move Arden one tile closer to compare the ordinary cut. The watch can answer from either square."},
 {"id":"mill_measured_guard","title":"Hold the mill road","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["measured_guard","consecutive","durability","tactical_rewind"],"rules":"The Mill watch is holding his ground. Tem can fire both opening arrows, and the watch can still answer once. Farther south, the Grain cart rider is poised to attack Sable.","steps":"Select Tem and inspect the Mill watch two tiles east. End the player phase with Sable in place to see her hold the road. Toggle Measured guard off to compare both exchanges."},
 {"id":"mill_far_guard","title":"Hold beneath the roof","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["far_guard","durability","tactical_rewind"],"rules":"Bastion Sable is two tiles from both the Roof marksman and the Wheel house guard. Her shield softens either counter if she holds her ground.","steps":"Attack either foe with Sable’s javelin. Recall the phase, move two tiles west, and preview the same foe to see how moving changes their damage."},
 {"id":"mill_issued_longbow","title":"Five arrows on the roof","chapter":22,"permadeath":false,"action_saves":true,"death_door":false,"flags":["convoy","enemy_gear","durability","tactical_rewind"],"rules":"The Roof marksman is the last enemy. His Watchtower bow has five uses left, and Sable is two tiles away.","steps":"Inspect his bow, then throw Sable’s javelin. If he counters, the recovered bow has one fewer use. Finish the chapter to find it in the convoy."},
 {"id":"mill_vengeance","title":"A cut before the bandage","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["vengeance","durability","tactical_rewind"],"rules":"Mara is at half HP and the wounded Mill watch is one tile east. Ivo can treat her from the road behind her.","steps":"Select Mara and inspect the watch. Recall the phase after attacking, then have Ivo heal Mara and compare her forecast. Aid now makes her safer, but the watch gets a chance to answer."},
 {"id":"mill_faultline","title":"A crack under the edge","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["durability","tactical_rewind"],"rules":"The Faultline axe can finish the wounded Mill watch in one hit. Mara has 11 HP and a backfire can take 12.","steps":"Select Mara and attack the watch one tile east. Use Phase recall to try the same roll after Ivo treats her. Change the seed to see a different roll."},
 {"id":"mill_cavalry_charge","title":"Three strides on the mill road","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["cavalry_charge","tactical_rewind"],"rules":"Jory and the Mill watch are evenly matched for attack speed. Jory has a straight run of three squares up the mill road.","steps":"Ride three tiles east to (8, 6), then attack the watch directly ahead. Recall the phase and approach his south flank at (9, 7) to compare the same lance without a follow-up."},
 {"id":"mill_interpose","title":"Stand beside Tem","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["interpose","durability","tactical_rewind"],"rules":"The Grain cart rider can reach Tem with his javelin. Sable is one tile south, ready to cover him.","steps":"Select Sable, then Assist an ally and Interpose for Tem. End the player phase to see Sable take the first hit on her shield. Restart the setup and end the phase without posting Sable to compare."},
 {"id":"mill_quick_volley","title":"Before the spear comes back","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["quick_volley","consecutive","durability","tactical_rewind"],"rules":"Tem is wounded. He has time to loose his follow-up arrows before the Mill watch can answer with a spear.","steps":"Select Tem and target the Mill watch two tiles east. If all four arrows land, they finish the watch before the reply. Recall before ending the phase and turn Quick volley off to compare the order."},
 {"id":"scribe_ferry_annex","title":"One more boat","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians"],"rules":"The late ferry clerk is one step from the annex. Bram is close enough to guard her, and the warrant runner is waiting on the other side.","steps":"End the phase with Bram beside Nessa to see her reach shelter. In a fresh copy, move Bram away before ending the phase and see what the warrant runner does."},
 {"id":"scribe_lockkeepers_landing","title":"Two dry coats at the ferry","chapter":21,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","field_ferries","supply_raids","hard_campaign","tactical_rewind"],"rules":"The tail brake at Pale Weir is pinned. The keeper has room to land two fighters between the ferry channels. Sable and Bram are in slots five and six.","steps":"Open Positions and choose Lockkeepers’ landing. Apply and deploy. Cover Nessa’s crossing to the north or ride toward the compositor’s yard before the Ledger foragers take the spare type."},
 {"id":"scribe_binders_lane","title":"The roof with the lead patch","chapter":21,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["field_talks","supply_raids","tactical_rewind"],"rules":"Ari and Bram mapped the old pack road, and the tail brake is pinned. Two forward approaches are ready.","steps":"Open Positions. Compare Lockkeepers’ landing between the channels with Binders’ lane beyond the east bank. The last two allies take the selected approach. Deploy and read the keeper’s reply."},
 {"id":"scribe_annex_skiff","title":"The skiff before the bell","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","field_ferries","tactical_rewind"],"rules":"Three enemy phases remain. Bram is at the annex skiff. Nessa is one square south, and the warrant runner is on the far bank.","steps":"Select Bram and choose Ferry with Nessa. Guard her last three steps to the annex. If she gets there, the Outlying levy patrol arrives two phases later at Mill Gate."},
 {"id":"scribe_escort_hold","title":"Stay for the last ferry","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","tactical_rewind"],"rules":"Tem has reached the kitchen stile. The other readings are filed, Lyra holds the writing room, and Nessa is two steps from shelter with Bram beside her.","steps":"Have Tem wait at the stile and end the phase. Choose Hold for the escort, then keep Bram by Nessa for another enemy phase. Compare with Finish the defense. March to Mill Gate to see whether Nessa opened the southern plank."},
 {"id":"scribe_press_yard","title":"The letters in his apron","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["supply_raids","hard_campaign"],"rules":"Lyra holds the writing room. Linnet has reached the compositor’s yard, where the Ledger foragers are close enough to take the spare type this phase.","steps":"Move Linnet one tile east and wait to secure the type and refill her tonic. Tem can cover the yard at longbow range. Replay and end the phase with the type unclaimed."},
 {"id":"scribe_stretcher_plank","title":"The width of the litter","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["field_talks","tactical_rewind"],"rules":"Meret and Linnet stand together at Scribe’s Close. Only the ally who starts the conversation spends their action.","steps":"Select Meret and choose Talk to Linnet. Previewing or locating the pair spends nothing. Advance the chronicle to see the plank at Mill Gate, or recall the phase to compare leaving the conversation unheard."},
 {"id":"beacon_charcoal_road","title":"The pale side of the stones","chapter":20,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog"],"rules":"Ivo has reached the charcoal lamp. Tem can see the path as far as the last bend, but someone is waiting beyond it.","steps":"Have Ivo wait at the lamp to light it. Then move Tem along the charcoal road and aim his longbow at the newly visible watcher."},
 {"id":"beacon_windlass","title":"One bolt on the north rail","chapter":20,"permadeath":false,"action_saves":true,"death_door":true,"flags":["siege_bells","durability","tactical_rewind"],"rules":"Tem is beside the North rail windlass. One bolt can reach as far as the High path watcher or Picket Chief Linn, eight tiles away.","steps":"Move Tem one tile east. Open North rail windlass and compare the forecasts before spending the bolt. Use Phase recall to try the other shot."},
 {"id":"beacon_runa","title":"Runa’s two roads","chapter":20,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","civilians","tactical_rewind"],"rules":"Runa is on the charcoal road. Her map can open a crossing at the abbey if she reaches the kiln. From the nearer stone byre she can warn the ferryman and delay the Ward’s runner.","steps":"Select Tem beside Runa and choose Guide to the stone byre, or cover the road east to the kiln. Runa walks one tile each enemy phase. Use Phase recall after guiding her to compare the two routes."},
 {"id":"beacon_east_ladder","title":"Three notes from the ladder","chapter":20,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","high_ground","hard_campaign"],"rules":"The eastern ladder lamp is still closed. Ivo has reached the lamplighter, and Tem is below the saddle. The Ladder levy arrives this enemy phase.","steps":"Have Ivo wait at the lamp. Send Tem to the bend two tiles east and one south to challenge the lookout with his longbow. Decide whether to stay when the levy comes up the southern road."},
 {"id":"beacon_long_sight","title":"A shot from the bend","chapter":20,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","long_sight","durability","tactical_rewind"],"rules":"Tem is a Sharpshooter. The Ladder lookout stands four tiles east, in sight and beyond Tem’s usual longbow range.","steps":"Hold position and select the lookout for a Long sight shot at −20 Hit. Move Tem one tile east to compare a more accurate shot that the lookout can answer."},
 {"id":"beacon_pinning_shot","title":"Hold the ladder","chapter":20,"permadeath":false,"action_saves":true,"death_door":true,"flags":["combat_arts","durability","tactical_rewind"],"rules":"Tem has a Watchtower bow. Pinning Shot spends 4 HP to hold a surviving grounded foe through the enemy phase.","steps":"Select Tem on the east road and target the Ladder lookout three tiles east. Choose Pinning Shot. Use Phase Recall to compare an ordinary draw from the same square."},
 {"id":"beacon_signal_relay","title":"The abbey answers","chapter":20,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","high_ground","hard_campaign"],"rules":"The north rail and charcoal signals are lit. Ivo has reached the eastern ladder.","steps":"Press G to locate the relay signals. Have Ivo wait at the eastern ladder to send the third signal. Continue to Scribe’s Close to see where the abbey laid the plank."},
 {"id":"beacon_contested_signal","title":"Keep the charcoal lamp lit","chapter":20,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","contested_signals","tactical_rewind"],"rules":"Marta reached shelter at Pale Weir. Her runner lit the charcoal signal. A wounded Torchrush raider can reach it this phase, and Sable is one tile south.","steps":"End the phase to see the raider put out the light. Defeat him and finish an action on the lamp to relight it. To keep the lamp lit, move Sable onto its tile before the raider acts."},
 {"id":"pale_enemy_winch","title":"The winch across the water","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","enemy_winches","enemy_order_preview","tactical_rewind"],"rules":"The lower surveyor can reach the far winch at Pale Weir. When it turns, the settling deck comes down and the old towpath rises.","steps":"End the phase with the old bridge empty to watch the surveyor switch the decks. In a fresh copy, move Sable one tile east onto the old deck to prevent the swing."},
 {"id":"pale_settling_basin","title":"At the turn of the watch","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering"],"rules":"Lyra has reached the maintenance winch. Bram is waiting on the island. Switching decks saves six tiles to the east bank and lifts the old towpath crossing.","steps":"Have Lyra switch the decks. Send Bram across the two planks and challenge the Lower lock surveyor on the far bank."},
 {"id":"pale_counterdeck","title":"Two decks, one chain","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","tactical_rewind"],"rules":"Pale Weir · Sable is on the towpath deck. The settling winch is linked to both crossings.","steps":"Select Lyra at the winch to see the two spans. Move Sable one square west and wait. Switch the decks with Lyra, then send Bram across the new route. Recall the phase to restore the towpath."},
 {"id":"pale_shutter_alarm","title":"An open shutter","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","hard_campaign","tactical_rewind"],"rules":"The Middle lock lamp shows the sluice mage, but the Ward recognizes the signal. The Stone road escort assembles early if the shutter opens.","steps":"Have Lyra wait on the Middle lock lamp. End the phase to see the escort muster near Sable. Replay and leave the shutter closed to keep the regular arrival on enemy phase three."},
 {"id":"pale_lower_patrol","title":"The surveyor makes his rounds","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","scouting_reports","tactical_rewind"],"rules":"Sera can see the Lower lock surveyor from the towpath. His rounds take him out of sight. Bram can reach the stone road by the bridge to the north.","steps":"End the phase and check the empty bank. Scout east along the northern bridge or stay on the towpath and wait for the surveyor to return. Phase Recall restores the current phase’s opening position."},
 {"id":"pale_infirmarian","title":"A book by the gauge","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","field_talks","tactical_rewind"],"rules":"Meret has found Linnet tending the Ward’s wounded on the lower towpath.","steps":"Select Meret beside Linnet and choose Talk. Linnet takes their place in the company and can heal on the next player phase. Use Phase Recall to restore the opening position."},
 {"id":"pale_tow_ring","title":"At the old tow ring","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["field_talks","tactical_rewind"],"rules":"Ari and Bram are beside the old tow ring. Bram remembers a pack road that stays above the ferry channel.","steps":"Select Ari and talk to Bram. The sketch opens Binders’ lane at Scribe’s Close. Recall the phase to compare, or use The roof with the lead patch in Debug to try the approach directly."},
 {"id":"pale_hold_line","title":"Shields at the winch","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hold_the_line","canto","tactical_rewind"],"rules":"The Winch guard covers the eastern bank. Bram can reach the line and fight, but he cannot spend unused movement on a mounted retreat after stopping there. Sable can hold the line for the company.","steps":"Select Bram and inspect one of the bracketed squares. Move north to (11, 6) and attack the guard east of him. Tarin can cast from two squares west of the guard."},
 {"id":"pale_shield_escort","title":"A shield beside the sluice","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["enemy_guard_pairs","tactical_rewind"],"rules":"The Winch guard shares the Sluice spark’s square and blocks the first landed hit.","steps":"Have Sera shoot two squares east to spend the ready guard. Send Lyra or Tarin after the mage. Phase Recall restores the ready guard."},
 {"id":"pale_gauge_keeper","title":"The mark at the feeder channel","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","hard_campaign","tactical_rewind"],"rules":"The pilots’ manifest earned the feeder beam. Marta can cross it to take her reading at the gauge house. The Stone road escort arrives above her approach on enemy phase three.","steps":"Move Tem or Sable to cover Marta on the far bank. Hold a unit on or beside her path until she reaches the gauge house. The surveyor is still the primary objective."},
 {"id":"pale_tailrace_brake","title":"Half a tooth before the white scratch","chapter":19,"permadeath":false,"action_saves":true,"death_door":true,"flags":["flood_surges","hard_campaign","tactical_rewind"],"rules":"Bram and Sera are on the low causeway. The incoming current flows east. Meret has reached the spillway brake.","steps":"Move Meret one tile south and have her wait to set the brake. End the phase to keep the crossing dry. Restart this setup and leave the brake untouched to see who the water carries."},
 {"id":"measures_pella","title":"Pella’s buttons at the scales","chapter":18,"stage":"camp","permadeath":false,"action_saves":false,"death_door":true,"release_rules":true,"flags":["hard_campaign","civilians"],"rules":"Pella reached the cooling shed. The quarry families can name the missing workers, and the relief clerk holds the escort’s papers.","steps":"Open Positions and inspect the amber triangle south of the company. The Late escort arrives on enemy phase six. Compare the same entrance with Pella still in the pen."},
 {"id":"measures_pella_held","title":"Pella’s buttons in the tally pen","chapter":18,"stage":"camp","permadeath":false,"action_saves":false,"death_door":true,"release_rules":true,"flags":["hard_campaign","civilians"],"rules":"Quartermaster Olt fell with Pella still in the pen. The quarry families have a bill for her confiscated apron. The Late escort arrives on enemy phase four.","steps":"Compare Positions with the cooling shed outcome. Guard the west road while a runner brings the scales ledger back to the receiving desk."},
 {"id":"measures_south_court","title":"The erased names","chapter":18,"permadeath":false,"action_saves":true,"death_door":true,"flags":["barriers"],"rules":"Lyra holds the west scales. Meret has reached the east gallery, and Jory is close to the bailiff in the southern court.","steps":"Move Meret to the clerk’s table and wait to collect a copy of the watch list. Send Jory across the south court to challenge the bailiff."},
 {"id":"measures_delivery_yard","title":"A receipt for the weight","chapter":18,"permadeath":false,"action_saves":true,"death_door":true,"flags":["local_companies","convoy","field_armories","hard_campaign"],"rules":"The Outer Pilots hold the west scales. Meret is at the delivery-yard equipment shelf. Sable is one square from the counterseal standard.","steps":"Take Meret to the armory and buy the Solace or Latch staff. Move Sable to the primary standard and hold both through enemy phase. The bonded riders arrive this phase."},
 {"id":"measures_records_stair","title":"The seal at the stair","chapter":18,"permadeath":false,"action_saves":true,"death_door":true,"flags":["commander_withdrawal","tactical_rewind"],"rules":"The House of Measures · Pell is close to the records stair with the seal. Sable can reach the exit in one step.","steps":"End the phase to see Pell withdraw. Restart this setup and move Sable one tile west onto the stair to make him fight for the exit."},
 {"id":"lantern_outer_berths","title":"The pilot’s tide slate","chapter":17,"permadeath":false,"action_saves":true,"death_door":true,"flags":["siege_bells"],"rules":"Lyra holds the lamp while Sera approaches the outer storm bell. That bell has one charge. The inner sounder still has two.","steps":"Move Sera off the crosswalk and onto the outer platform. Ring the bell at the Breakwater runner, then read the slate the pilot left there."},
 {"id":"quay_pilots_seal","title":"One order for two berths","chapter":17,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","engineering","local_companies","tactical_rewind"],"rules":"Lyra holds the landing. Sera and Oren are each one tile from a pilot. They can use the same seal once.","steps":"Have Sera wait at the outer post to stop the cutters on phase five, or have Oren wait at the chain desk to stop the south boarder on phase six. At Weights and Measures, the outer pilots hold the west scales or the chain pilot offers Bonded yard under Positions."},
 {"id":"quay_grain_barge","title":"A place on the grain barge","chapter":17,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","reserve_pause","local_companies","tactical_rewind"],"rules":"The kiln’s delivery book sent the Contract swords to the east gangway. They arrive this phase, along with the cutters if their order goes through. Meret is on the gangway.","steps":"Open the field map to find the swords’ landing. Spend the seal with Sera at the outer post or Oren at the chain desk, then end the phase. The seal only recalls the reserve named at its post."},
 {"id":"quay_ferry","title":"The knot at the outer berth","chapter":17,"permadeath":false,"action_saves":true,"death_door":true,"flags":["field_ferries","tactical_rewind"],"rules":"Jory is at the near berth. The ferry is ready to cross the water to the outer moorings. Sable is on the far pier.","steps":"Have Jory cross on the quay ferry. The ferry stays on the outer pier. Move Oren onto the near berth and call it back, or use Phase recall to restore the departure."},
 {"id":"quay_guard_break","title":"A spear at the chain","chapter":17,"permadeath":false,"action_saves":true,"death_door":true,"flags":["weapon_break","tactical_rewind"],"rules":"The Contract swords have reached the inner berth. Sable can use her spear’s advantage to break their guard and prevent a counter.","steps":"Select Sable and attack the Contract swords one tile east. Try again with Weapon triangle break off to compare the same exchange."},
 {"id":"quay_manifest","title":"Names on the pilots’ manifest","chapter":17,"permadeath":false,"action_saves":true,"death_door":true,"flags":["courier","field_ferries","tactical_rewind"],"rules":"Jory stands at the pilots’ manifest. Lyra has the quay lamp. Holding the lamp is still the objective.","steps":"Collect the manifest, then bring it to the green receiving station at the outer mooring. The ferry shortcuts the water. Sable can cover the landing or take the manifest from Jory. Finish the defense to hear the witnesses at the weighhouse."},
 {"id":"quay_hooded_lamp","title":"A light for the ferry","chapter":17,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","field_ferries","courier","contested_signals","scouting_reports","tactical_rewind"],"rules":"The kiln’s oil keeps the hooded lamp lit. It shows the Upper slip bow on the north gangway. Jory has the pilots’ manifest at the ferry and still needs sight of the far berth.","steps":"Select Meret at the lamp. Hover over Light the far ferry berth to preview which tiles enter or leave sight. Turn the hood, then have Jory take the quay ferry with the manifest."},
 {"id":"kiln_ash_yard","title":"A shot across the loading yard","chapter":16,"permadeath":false,"action_saves":true,"death_door":true,"flags":["high_ground"],"rules":"Sera and the Ash-bank watch both have bows that reach three tiles. The watch has the high ground.","steps":"Inspect the three-tile exchange. Then move Sera onto the ash bank and compare the forecast when the two archers share the same height."},
 {"id":"kiln_renewal","title":"The two dressings","chapter":16,"permadeath":false,"action_saves":true,"death_door":true,"flags":["renewal","tactical_rewind"],"rules":"Meret has stopped beside the delivery book to wrap her burned hand. The Granary surgeon is wounded too, and Sera has the room in her sights.","steps":"Select Sera and target the surgeon two tiles west. Cancel the forecast and end the phase to see the surgeon dress their wound. Meret recovers on the company’s next phase. Then compare Sera’s forecast against the surgeon’s new health."},
 {"id":"kiln_surgeon_pass","title":"The surgeon’s pass","chapter":16,"permadeath":false,"action_saves":true,"death_door":true,"flags":["surrender","convoy","renewal","tactical_rewind"],"rules":"Meret and Sable have cornered the wounded Granary surgeon. The surgeon will recover if you give her time. Olt is one blow from defeat.","steps":"Select Meret and offer terms to the surgeon one tile west. Grant safe conduct, then have Lyra defeat Olt and continue to Lantern Quay. Use the opening save to compare what happens if you impound the staff."},
 {"id":"kiln_drive_back","title":"Make room at the kiln","chapter":16,"permadeath":false,"action_saves":true,"death_door":true,"flags":["combat_arts","civilians","durability","tactical_rewind"],"rules":"Sable has a Kiln pike. The guard is between Meret and Pella. Drive Back costs 4 HP and moves a surviving foe if the blow deals damage and both fighters are still standing.","steps":"Select Sable and target the Kiln door guard. Choose Drive Back to mark his landing in amber. Once he gives ground, send Meret into the open lane."},
 {"id":"kiln_night_watch","title":"The watch and the cargo list","chapter":16,"permadeath":false,"action_saves":false,"death_door":true,"release_rules":true,"flags":["hard_campaign","civilians","tactical_rewind"],"rules":"The Night watch marches this enemy phase. Pella is in the tally pen beside the delivery book.","steps":"Move Sable one tile north and choose Send the book. Free Pella with Meret. To compare, restart and let the watch arrive. Sable can Copy the cargo list next turn to earn a landing at Lantern Quay."},
 {"id":"quay_grain_landing","title":"The watch and the cargo list at Lantern Quay","chapter":17,"stage":"camp","permadeath":false,"action_saves":false,"death_door":true,"release_rules":true,"flags":["hard_campaign","fog","courier","field_ferries"],"rules":"The cargo copy earned two places on the grain boat. The Contract swords still land on the inner pier in enemy phase three.","steps":"Open Positions and choose Grain landing. Put Sera and Meret on the outer pier. Compare their routes to the manifest and storm bell with the company’s main approach."},
 {"id":"kiln_tally_pen","title":"The tally pen","chapter":16,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","tactical_rewind"],"rules":"The Ward took Pella while the company was on the loading road. Meret has reached her pen by the delivery book.","steps":"Select Meret and choose Free Pella. Keep an ally near Pella on the road back to the cooling shed before you defeat Quartermaster Olt."},
 {"id":"kiln_firing_floor","title":"The wash tender’s apron","chapter":16,"permadeath":false,"action_saves":true,"death_door":true,"flags":["steam_vents","hard_campaign"],"rules":"The warrants earned a plank over the wash channel. Sable and the drying floor guard are standing over grates due to discharge this phase.","steps":"Send Meret over the plank and have her wait at the valve to divert the steam. Replay with the valve untouched to compare the damage to both armies."},
 {"id":"kiln_impounded_warrants","title":"The chest on the drying floor","chapter":16,"permadeath":false,"action_saves":true,"death_door":true,"flags":["treasure","chest_raids","hard_campaign","tactical_rewind"],"rules":"The Toll chest porter escaped at the Bent Mile. The Drying floor guard has the key. The east kiln relief is due this phase.","steps":"Have Silas pick the chest or take the guard’s key and let Meret open it. Inspect the recovered ingots and use Phase recall to compare the choices."},
 {"id":"cinderford_orchard","title":"The baskets across the orchard","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["supply_raids"],"rules":"Ivo has crossed the lower footbridge with one field tonic left. The orchard raider reaches the baskets this turn if no one secures them.","steps":"Send Ivo to the baskets and finish his action. Restore the setup and end the phase without securing them to see the raid."},
 {"id":"cinderford_mill_dispatch","title":"Before the third mill bell","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","tactical_rewind"],"rules":"The Mill bridge watch has seven HP and holds the signal post. The Ferry levy is due this enemy phase.","steps":"Lyra and Sera can attack the weakened watch. Move Oren onto (10, 7) and wait to remove the levy order. Recall the phase to compare allowing the riders to arrive."},
 {"id":"cinderford_ferry","title":"The wagons above the chain","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign"],"rules":"Lyra is at the ferry. The bow covers the ropewalk, and Hard forces add a mounted reserve after this player phase.","steps":"Have Lyra wait at the ferry slate. Sera can trade arrows with the Ropewalk bow while Ivo crosses behind her. End the phase to see the Ferry levy arrive."},
 {"id":"cinderford_ropewalk","title":"Leave a coil on the bank","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","engineering","tactical_rewind"],"rules":"Pell is one step from his rope shed. The company can guide him over the ferry cut, but the Ropewalk bow is watching him.","steps":"Select Lyra and guide Pell to the ferry slip. Keep someone beside him as he crosses. Or end the phase to let him take shelter in the shed. The ferry alternate opens Ropewright’s lane at Reed Crossing."},
 {"id":"cinderford_smite","title":"Across the ferry cut","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["smite","tactical_rewind"],"rules":"Oren and Sera have reached a narrow stretch of the ferry cut. The Ropewalk bow watches the far bank.","steps":"Select Oren, choose Assist an ally, then preview Smite on Sera. After confirming the landing, select Sera and shoot the Ropewalk bow two tiles east. Recall the phase to restore the crossing and the shot."},
 {"id":"cinderford_reposition","title":"Room on the towpath","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["reposition","tactical_rewind"],"rules":"The Ropewalk bow has a clear view of the approach. Oren can make room for Sera to shoot from the towpath.","steps":"Select Oren and choose Assist an ally → Reposition for Sera. Oren holds his square. Confirm the landing, select Sera, then shoot the Ropewalk bow two tiles east."},
 {"id":"cinderford_art_training","title":"One stroke from ready","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["combat_arts","art_training","tactical_rewind"],"rules":"Lyra has three Sword practice points. One more strike opens Slip the Guard. Weapon proficiency bonuses are off.","steps":"Select Lyra and target the Ropewalk bow one tile east. Read the locked art, make an ordinary attack, then end the phase and forecast the new art. Phase Recall before ending the phase returns Lyra to three practice points."},
 {"id":"windscar_dispatch_start","title":"The embassy packet at dawn","chapter":6,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["courier","hard_campaign","fog","fog_walls","forecast_snow","contested_signals","reserve_pause","high_ground","tactical_rewind"],"rules":"Silas starts on the packet. Bram is beside him. The carters, dockhands and last pilot have each offered a route for the company.","steps":"Open Positions. Locate the pickup and receiving station. Compare the three routes, then deploy. Collect the packet with Silas or swap Bram into slot two first. Only one recall can be sent."},
 {"id":"windscar_packet","title":"The packet on the lower road","chapter":6,"permadeath":false,"action_saves":true,"death_door":true,"flags":["courier","high_ground"],"rules":"Silas has carried the embassy packet to the last slope. Bram has enough movement to reach the receiving station. A longbow watches from the ridge.","steps":"Pass the packet from Silas to Bram. Follow the lower road to the station and deliver it. Inspect the ridge bow’s range before choosing your route."},
 {"id":"windscar_snow","title":"Below the snow line","chapter":6,"permadeath":false,"action_saves":true,"death_door":false,"flags":["forecast_snow","tactical_rewind"],"rules":"Snow has filled the upper stair. Una’s guides are keeping the sheep track below the rocks open.","steps":"Select Bram at the fork and inspect the upper stair at (7, 2). Compare his reach with Snowdrifts off. Select Lyra on the ridge and attack the arcanist one tile east to see the same snow in close-up."},
 {"id":"windscar_road_camp","title":"The guides’ copy","chapter":6,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","high_ground"],"rules":"Lyra has reached the guides’ camp below the ridge. The Ravine patrol and Switchback outrider arrive at the end of this player phase.","steps":"Have Lyra wait at the camp to recover a tonic and leave a copy of the order. Keep Sera outside the arriving patrol’s reach or cover the southern approach with Bram."},
 {"id":"windscar_ravine_lamp","title":"Keep the ravine lamp burning","chapter":6,"permadeath":false,"action_saves":true,"death_door":true,"flags":["courier","fog","fog_walls","contested_signals","hard_campaign","high_ground","tactical_rewind"],"rules":"Vela is at the cold waylamp. Bram is carrying the embassy packet. A longbow watches the track beyond the rock, and a runner is coming to snuff the lamp.","steps":"Select Vela and choose Wait / secure position to light the waylamp. Hold the post until Bram is through. Leave it empty on a later phase to see the runner try to snuff it. Recall the opening phase to try the unlit route."},
 {"id":"windscar_pilot_stair","title":"A rope for the last pilot","chapter":6,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","fog","tactical_rewind"],"rules":"The Mole relief got through at Glass Harbor. A pilot stayed at the signal to light the way home for the boats. She knows a narrow stair down to the sheep track.","steps":"In Positions, choose Pilot’s stair. Select Bram in slot six to check his first move. Deploy and light the ravine lamp to reveal the bow on the sheep track. Keep someone on the post when the runner arrives."},
 {"id":"windscar_flour_track","title":"The road the carters kept","chapter":6,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","fog","tactical_rewind"],"rules":"The Glass Harbor flour reached the road camp. The carters can take the last two deployment slots up a narrow track near the ravine recall post.","steps":"Open Positions, choose Flour cart track and deploy. Move Bram one tile north to the ravine post and spend Kest’s recall there. Watch for the South road patrol on enemy phase three."},
 {"id":"windscar_canvas","title":"The canvas between the rocks","chapter":6,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","fog","tactical_rewind"],"rules":"The harbor crews sent part of their windbreak up the pass. The marked flour also reached the road camp.","steps":"Open Positions and compare Canvas screen on the upper road with Flour cart track at the ravine post. Either route moves the last two deployment slots."},
 {"id":"hallow_granary_screen","title":"Through the granary wall","chapter":3,"permadeath":false,"action_saves":true,"death_door":true,"flags":["barriers"],"rules":"Mara has reached the south screen. Sera has a shot from behind her. Lyra is waiting to cross once it falls.","steps":"Have Mara strike the wall, then finish the breach with Sera. Send Lyra through the new opening toward Prior Ash."},
 {"id":"hallow_attendance_roll","title":"What the roll leaves out","chapter":3,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","hard_campaign","tactical_rewind"],"rules":"Rook is at the gallery wicket and Esme is one tile from the attendance roll. Opening the wicket early alerts the Tithe guard.","steps":"Select Rook to see the guard’s approach in gold. Open the gallery wicket, bring Sera through, and have Esme read the roll. Recall before ending the phase to close the wicket again, or end the phase to see the guard assemble."},
 {"id":"hallow_infirmary","title":"Take the patients to the garden","chapter":3,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians","tactical_rewind"],"rules":"Esme is beside the infirmary patients. The eastern garden door is open and the watch is near the well.","steps":"Guide the patients with Esme. Keep someone nearby through the seven-tile crossing. Shelter the patients and finish the battle to open the Sisters’ track at Kingsroad."},
 {"id":"outer_harbor_coffer","title":"The tide book at Glass Harbor","chapter":5,"permadeath":false,"action_saves":true,"death_door":true,"flags":["treasure"],"rules":"Nell has reached the outer pier beside the cargo coffer. The crane watch guards the approach with a Longbow. Sera holds the far end of the crosswalk.","steps":"Pick the cargo coffer with Nell, or steal the crane watch’s key first. Examine the longbow’s three-tile reach on the approach."},
 {"id":"harbor_sling_bridge","title":"The porters’ sling bridge","chapter":5,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign"],"rules":"The porters used the freight orders from Kingsroad to tie a bridge across the gap. Nell has reached the crosswalk. The Eastern firewatch is due this enemy phase.","steps":"Move Nell east across the sling bridge. Sera can challenge the guard from the crosswalk. Send Dax to the southern unloading stage and choose Release the flour to collect field tonics."},
 {"id":"harbor_quay_lamps","title":"A light on the market quay","chapter":5,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog"],"rules":"Dax has reached the lantern on the market quay. Fog hides Admiral Vale and the longbow on the loft. The second quay lamp is beside the bonded stores.","steps":"Move Dax one square east and choose Light market lamp. Take Sera along the same path to challenge the knight beside the lantern."},
 {"id":"harbor_receipt_lamp","title":"Six names on the quay","chapter":5,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","tactical_rewind"],"rules":"The company brought the Kingsroad toll receipts. The market porters recognized the six names and opened their lamp for the first landing.","steps":"Deploy at Glass Harbor and read Dax and Cassian’s report. Check the light along the market warehouses. The lamp at the bonded stores still needs someone to reach it."},
 {"id":"harbor_breakwater","title":"Before the relief sees the light","chapter":5,"permadeath":false,"action_saves":true,"death_door":true,"flags":["field_ferries","hard_campaign","tactical_rewind"],"rules":"Dax is by the breakwater ferry at the south landing. The Mole relief is due on enemy phase eight. A keeper stands at the far end of the stone walk.","steps":"Take the ferry with Dax. On the next player phase, have him raise the storm flag at the mole signal to turn the relief back. Nell can call the boat back, or use Phase Recall to restore the first landing."},
 {"id":"dock_casting_axe","title":"A cast across the cooperage","chapter":5,"permadeath":false,"action_saves":true,"death_door":true,"flags":["durability"],"rules":"Dax has a Casting axe. The Cooperage watch can answer a two-tile throw with its bow.","steps":"Select Dax and target the Cooperage watch without moving. Compare that exchange with stepping one tile north and using the axe at close range."},
 {"id":"greywood_wheel","title":"The last wheel through Greywood","chapter":2,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians"],"rules":"Eda is one square from the charcoal shelter. A patrol bow is beside her. Oren can reach the shelter to keep her free.","steps":"Move Oren next to Eda and end the phase. Try leaving her without a guard to see what the patrol does."},
 {"id":"greywood_charcoal_guard","title":"The blocked charcoal shelter","chapter":2,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","civilians","fog","reserve_pause","tactical_rewind"],"rules":"It is player phase five. Eda is one square from the charcoal shelter, but the wounded Charcoal guard occupies the door. Tarin can attack him from two tiles away. The Lantern patrol is also beside Eda.","steps":"Inspect the orange shelter and its next-step preview. End the phase with Tarin beside Eda to see her wait at the closed door. Restart this setup and have Tarin defeat the guard before ending the phase. Eda can then reach the shelter."},
 {"id":"greywood_kiln_lamp","title":"The lamp under the eaves","chapter":2,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","hard_campaign"],"rules":"Ivo is near the high lamp at the east creek. The Kiln relief follows it on this enemy phase. A watcher with a Longbow stands beyond the upper crossing.","steps":"Have Ivo read the order in the lamp shelter. Watch for the Creek watch when the lower window lights. Sera can move onto the bridge and take a three-tile shot. Try leaving the lamp high to see the relief cross."},
 {"id":"greywood_plank_lamp","title":"A lamp for the ferryman’s boy","chapter":2,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog"],"rules":"The ferry family laid two boards and lit the east bank after receiving medicine at Cinderford. The Creek watch above the landing is visible from across the water.","steps":"Send Oren east across the new crossing. Keep him clear of the Creek watch’s longbow range, or bring a second fighter across to challenge the bow."},
 {"id":"reed_south_approach","title":"Below the toll chain","chapter":1,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering"],"rules":"Lyra reaches the winch below the toll chain. The old deck is upright. Tarin is one square behind her.","steps":"Have Lyra lower the floodgate deck. Move Tarin across the two new bridge tiles and challenge the Towpath guard on the far bank."},
 {"id":"reed_flour_wagons","title":"The mill stair landing","chapter":1,"permadeath":false,"action_saves":true,"death_door":true,"flags":["civilians"],"rules":"The ferry slate opened the landing. A watch stands beside the wagons, and Lyra is next to them.","steps":"End the player phase with Lyra beside the wagons. End the next phase to see them reach shelter. Start again, move Lyra west along the path and end the phase to see the detention."},
 {"id":"reed_two_wagon_roads","title":"Two roads for the flour","chapter":1,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","civilians","tactical_rewind"],"rules":"The wagons reached the fork. Mara can guide them into the drying shed or cover the longer road to the mill.","steps":"Select Mara and choose Guide to the drying shed, then end the phase. Recall the phase and let the wagons take the mill road instead. Keep an ally near the wagons until they arrive, then claim Renn’s standard to see what changes at Greywood."},
 {"id":"reed_millrace_orders","title":"An order for the charcoal road","chapter":1,"permadeath":false,"action_saves":true,"death_door":true,"flags":["engineering","tactical_rewind"],"rules":"Lyra is at the millrace winch. Sera is one tile north and can reach the copyhouse as soon as the deck comes down. The Lock-road collector arrives this enemy phase.","steps":"Lower the deck with Lyra. Send Sera to the copyhouse and finish her action to recall the collector. The false order sends the Greywood Lantern patrol to the charcoal road two phases late. Recall the phase to try missing the deadline."},
 {"id":"reed_toll_lamp","title":"A light at the tollhouse","chapter":1,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","tactical_rewind"],"rules":"Lyra is at the unlit toll lamp beyond the north bridge. Renn and the steps lie in fog to the east.","steps":"Select Lyra and wait to light the lamp. Sera can see the stairs and move through the newly scouted ground. Recall the phase to close the shutters again."},
 {"id":"reed_toll_relief","title":"A light beneath the toll chain","chapter":1,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","fog","staff_arts","durability","reserve_pause","tactical_rewind"],"rules":"The toll lamp reveals Renn, but lighting it calls the Tollhouse relief onto the field this enemy phase. Ivo has a three-charge Lantern staff. Leave the shutter closed and the relief arrives on enemy phase five.","steps":"Have Ivo Kindle light at (11, 3) to reveal Renn without raising the signal. Recall the phase, then have Lyra wait on the toll lamp to compare the reserve warning and the exposed road. End the phase if you want to see the relief arrive."},
 {"id":"reed_command_range","title":"Orders under the chain","chapter":1,"permadeath":false,"action_saves":true,"death_door":true,"flags":["command_range","tactical_rewind"],"rules":"Renn calls the crossing guard’s steps from the tollhouse. Tarin can hear Renn but is just out of reach of Lyra’s orders. Oren has reached the tollhouse door.","steps":"Check Tarin’s attack on the guard one tile east. Move Lyra one tile east to bring Tarin into command range. Have Oren defeat Renn one tile north to take away the guard’s bonus. Compare Tarin’s forecast after each move."},
 {"id":"kingsroad_approaches","title":"The two roads from Hallow","chapter":4,"stage":"camp","permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","fog","tactical_rewind"],"rules":"The carters brought flour through the screen and the infirmary patients reached the garden door. Both groups have offered a route into Kingsroad. The towpath lamp is still dark.","steps":"Open Positions. Choose Sisters’ track and select Bram in slot six to see whether he can reach the lamp. Try Carters’ track to put him near the eastern crossings. Compare the ground he can cover from the main road."},
 {"id":"kingsroad_quay","title":"The quay register","chapter":4,"permadeath":false,"action_saves":true,"death_door":true,"flags":[],"rules":"Bram has reached the end of the southern towpath on turn four. A Quay watch bow covers the register. The Crown relief rider is due at the end of this player phase.","steps":"Send Bram to the register and finish his action to turn the signal and recall the rider. Leave the book untouched and end the phase to see the rider arrive instead."},
 {"id":"kingsroad_freight","title":"Both orders for the flour","chapter":4,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign"],"rules":"Bram is on the west bank of the weigh-yard. The East toll escort is due this enemy phase. Sera has a longbow and can challenge the bow covering the far landing.","steps":"Use Sera’s longbow from the opposite bank. Send Bram across the lower bridge and have him wait at the freight orders. Try leaving the orders unread to see the escort arrive."},
 {"id":"kingsroad_wagon_barn","title":"The carts below the weigh-yard","chapter":4,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","fog","tactical_rewind"],"rules":"The toll escorts have turned away. The East gate rider arrives on enemy phase eight. Cassian can release the wagons before the rider reaches the barn.","steps":"Send Bram over the south crossing. Sera can shoot the barn guard from three tiles away. Move Cassian two tiles east and wait at the barn. Choose Flour wagons in Positions when you reach Glass Harbor."},
 {"id":"spell_exertion","title":"The cost of thunder","chapter":4,"permadeath":false,"action_saves":true,"death_door":true,"flags":["spell_exertion"],"rules":"Tarin has six HP and a Thunder folio. The road mage carries a lighter Gale folio. Ivo has reached Tarin’s shoulder.","steps":"Check Tarin’s forecast against the mage. It allows one cast at three HP. Try healing Tarin first to afford a second cast, or cast now and then inspect his reach."},
 {"id":"heavy_weapon_recovery","title":"The guard after the blow","chapter":4,"permadeath":false,"action_saves":true,"death_door":true,"flags":["heavy_weapon_recovery","tactical_rewind"],"rules":"Lyra has a Tempered sword. Swinging first leaves her with −2 Defense and Resistance until her next phase. Oren can block the approach behind her.","steps":"Check Lyra’s forecast against the guard to her east. Attack and inspect her defenses. Recall before ending the phase to compare with the rule off, or cover her with Oren before the enemy moves."},
 {"id":"exposing_strikes","title":"An opening at Kingsroad","chapter":4,"permadeath":false,"action_saves":true,"death_door":true,"flags":["exposing_strikes","durability"],"rules":"Lyra has a Dueling blade and Sera has a clear shot at the javelin guard. Oren’s shield arm is exposed. Ivo has a Mending staff.","steps":"Check Sera’s damage first. Have Lyra land a hit before Sera fires. Then use Restore on Oren, or leave him exposed through the next enemy phase and his own turn."},
 {"id":"disarming_blow","title":"Catch the guard’s weapon","chapter":5,"permadeath":false,"action_saves":true,"death_door":true,"flags":["disarming_blows","durability","tactical_rewind"],"rules":"Lyra carries a Hookguard sword. A damaging Disarming Blow disables the standing guard’s weapon after the exchange. Oren starts disarmed, and Ivo can use Restore.","steps":"Attack one tile east with Lyra and choose Disarming Blow in the forecast. Then move Oren out of danger or have Ivo restore his weapon before the phase ends."},
 {"id":"rescue_load","title":"The weight of the shield","chapter":7,"permadeath":true,"action_saves":true,"death_door":true,"flags":["rescue_load","dismount"],"rules":"Oren has one phase left on the south walk. Lyra and Bram can both help. Ivo waits near the north crossing while enemy sentries hold their posts.","steps":"Compare the load shown for Lyra and mounted Bram before lifting Oren. Next player phase, trace the shortest path to Ivo. Start again with Rescue loads off to compare the standard two-move cost."},
 {"id":"field_stabilize","title":"One more phase at the aqueduct","chapter":7,"permadeath":true,"action_saves":true,"death_door":true,"flags":["field_stabilize","rescue_load","tactical_rewind"],"rules":"Oren is bleeding on the south walk. Ivo has spent his action. Lyra or Bram can carry Oren or spend a tonic to keep him alive through this phase.","steps":"Select Lyra, then Oren. Stabilize him and end the phase. Next turn, bring Ivo from the north crossing and revive Oren before the dressing runs out."},
 {"id":"tether_staff","title":"Clear the ferry steps","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["staff_arts","durability"],"rules":"Ivo has borrowed a Tether staff. The east cloister guard can throw at the ferry steps. Tem is waiting with the ferry clause.","steps":"Draw the guard onto the square north of Ivo, then send Tem to read at the steps. Try the eastern arrival square to see which tiles the guard can still reach."},
 {"id":"second_colors","title":"A second set of colors","chapter":0,"stage":"camp","permadeath":false,"action_saves":true,"death_door":false,"flags":["class_transfer","proficiency","skill_assignment"],"rules":"The crossing needs a mounted scout or a second staff. The four recruits at Cinderford can train for a different post.","steps":"Open a company record and choose Change class. Compare the new movement, defenses and weapon before committing. Deploy the recruit to use the new class. Restart the setup to try another posting."},
 {"id":"training_seals","title":"Two seals at Kingsroad","chapter":4,"stage":"camp","permadeath":false,"action_saves":true,"death_door":false,"flags":["limited_promotions"],"rules":"Lyra, Oren, Sera and Ivo reach level ten together. The company has two training seals.","steps":"Open each company record and compare Advanced training paths. Spend the two seals on different roles or save one for another recruit. Restart the setup to try another pair."},
 {"id":"promotion_weapons","title":"Steel for the landing","chapter":0,"stage":"camp","permadeath":false,"action_saves":true,"death_door":false,"flags":["promotion_weapons","proficiency"],"rules":"Lyra and Sera are ready for advanced training. A Standard Bearer learns lances. A Pathfinder learns swords. Practice belongs to each weapon family.","steps":"Choose Pathfinder for Sera and Standard Bearer for Lyra. Open each arsenal to inspect the weapon families. Deploy, select Sera, then choose Change field weapon to draw a sword when a raider closes to one tile."},
 {"id":"growth_study","title":"Practice at Cinderford","chapter":0,"permadeath":false,"action_saves":true,"death_door":false,"flags":["variable_growth"],"rules":"Lyra, Sera and Ivo are one action from their next level. Each class has its own odds.","steps":"Have Ivo heal Lyra, then take Lyra and Sera across the ford to gain experience. Restart with the same seed to repeat the gains. Turn off Variable stat growths in Options to compare fixed gains."},
 {"id":"camp_experience","title":"Lessons at Kingsroad","chapter":4,"stage":"camp","permadeath":false,"action_saves":true,"death_door":false,"flags":["camp_experience"],"rules":"The company has 150 XP set aside. Rook and Sera are close to another level.","steps":"Open a company record and spend camp experience on a recruit. Compare training several fighters near their next level with giving one fighter most of the pool. Restart the setup to try another allocation."},
 {"id":"camp_drills","title":"One afternoon at Kingsroad","chapter":4,"stage":"camp","permadeath":false,"action_saves":true,"death_door":false,"flags":["camp_experience","camp_drills"],"rules":"The company has 150 XP to spend at Kingsroad. Rook and Sera only need 30 XP for their next level.","steps":"Open Sera’s company record and choose Camp drills. Trade 75 XP for an exact stat gain, or spend the 30 XP to let her level up."},
 {"id":"rest_draughts","title":"One draught before Kingsroad","chapter":4,"stage":"camp","permadeath":false,"action_saves":true,"death_door":false,"flags":["fatigue","rest_draughts"],"rules":"Oren and Ivo are too fatigued to deploy. The company has one draught left for this section.","steps":"Open Oren’s or Ivo’s company record and use the rest draught. Return to the war council and put the recovered recruit in the formation. Restart this setup to compare the other choice."},
 {"id":"camp_sparring","title":"An ingot in the practice court","chapter":0,"stage":"camp","permadeath":true,"action_saves":true,"death_door":true,"flags":["camp_sparring","forging"],"rules":"The quartermaster lends weapons for one practice exchange. An open bout offers experience. The guild keeper takes a stake of one forge ingot.","steps":"Open Lyra, Oren or Sera’s record and choose Practice bout. Compare the two opponents and rewards. Restart this setup with a different seed, or choose another recruit."},
 {"id":"gate_notebook","title":"The gatekeeper’s notebook","chapter":3,"stage":"camp","permadeath":false,"action_saves":true,"death_door":false,"flags":["family_traditions","proficiency","skill_assignment"],"rules":"Rook arrives at the gate with his foster father’s old roster. Oren has earned twelve lance practice and prepared Steady hand.","steps":"Open Rook’s company record and read the family notebook. Choose a technique, then deploy him and inspect his inherited skill. Restart the setup to compare another choice."},
 {"id":"stand_fast","title":"Rook at the abbey gate","chapter":3,"permadeath":false,"action_saves":true,"death_door":false,"flags":["skill_assignment","durability"],"rules":"Rook has prepared Stand fast. He can counter twice above half health if he stays on his square and his lance has the reach and uses.","steps":"End the phase with Rook in place and watch his exchange with the sword guard. Restart, move Rook before ending the phase, or switch off Assign combat skills to compare."},
 {"id":"first_draw","title":"The blade at the bend","chapter":15,"permadeath":false,"action_saves":true,"death_door":true,"flags":["first_draw","durability","tactical_rewind"],"rules":"The wounded Southfold guard can draw before Lyra swings. Sera has a shot from two tiles away.","steps":"Forecast Lyra’s attack on the guard one square east. Check who strikes first and who could fall. Cancel and forecast Sera’s shot to see how range changes the exchange."},
 {"id":"leader_standard","title":"The tollhouse standard","chapter":1,"permadeath":false,"action_saves":true,"death_door":true,"flags":["commander_standard"],"rules":"Oren has reached the tollhouse’s standard. Only Lyra can claim it under this rule. The tollmaster is still beside the gate.","steps":"Move Oren off the standard. Bring Lyra onto it and choose Claim primary standard. Restart and disable Leader claims the primary standard to compare."},
 {"id":"salt_wings","title":"Wings over the salt piers","chapter":5,"permadeath":false,"action_saves":true,"death_door":false,"flags":["reedwings","canto"],"rules":"Bram rides a reedwing off the quay. The archer on the middle pier covers the water around him.","steps":"Choose Bram and move over the open water between the bridges. Inspect the pier archer’s range before throwing a javelin. A bow triples its weapon might against a reedwing. At camp, use a Rider’s company record to change mounts."},
 {"id":"harbor_crosswinds","title":"The shelter of the salt pier","chapter":5,"permadeath":false,"action_saves":true,"death_door":false,"flags":["reedwings","crosswinds","canto","tactical_rewind"],"rules":"A squall crosses the water beside the salt pier. Vela can raise the canvas screen while Bram keeps his action for the crossing.","steps":"Compare Bram’s reach to the open water at (5, 8). Send Vela one tile south to the windbreak and wait. Check Bram’s reach again."},
 {"id":"first_lesson","title":"At Oren’s shoulder","chapter":0,"permadeath":false,"action_saves":true,"death_door":false,"flags":["field_lessons"],"rules":"Lyra and Oren have reached support rank C. They hold neighboring squares at Cinderford.","steps":"Select Oren and choose Assist an ally to teach Lyra Set your feet. Leave her in place for four extra defense against physical attacks. Restart the setup and have Lyra teach Oren Find the opening for extra damage on player phase."},
 {"id":"field_rallies","title":"Hold together at Cinderford","chapter":0,"permadeath":false,"action_saves":true,"death_door":false,"flags":["field_rallies"],"rules":"Oren has crossed the ford. Lyra, Sera and Ivo each have an order for nearby allies.","steps":"Use Lyra’s Close ranks to protect Oren before he attacks. Restart and use Sera’s Sight the line to improve his aim. Ivo’s Ward in step protects the allies on his side of the ford from magic."},
 {"id":"forecast_rain","title":"Rain on the Bent Mile","chapter":15,"permadeath":false,"action_saves":true,"death_door":false,"flags":["forecast_rain"],"rules":"It is turn two. Rain makes the field crossing slow, and the paved wagon road is still firm.","steps":"Select Bram at the fork. Move toward the toll gap at (8, 4) to take the paved route. Restart and turn off Forecast rain to compare the direct route across the field."},
 {"id":"press_room","title":"The furnace press","chapter":9,"permadeath":false,"action_saves":true,"death_door":false,"flags":["armored_press"],"rules":"Flint works a four-square carriage on the east bank. Each of its three sections braces him against both weapon and magical attacks.","steps":"Inspect each section. Mara’s axe has leverage on the wheel, Tarin’s magic opens the type bed, and Oren’s lance can spring the latch. Attack the plates in any order, or take your chances with the armored captain."},
 {"id":"bridge_companies","title":"Three companies at the ford","chapter":0,"permadeath":false,"action_saves":true,"death_door":false,"flags":["battalions"],"rules":"Oren leads the Bridge Wardens at the mouth of the bridge. Lyra’s Post Runners and Ivo’s Field Kitchens wait on the western approach.","steps":"Open Oren’s Hold the line and preview the east-facing rank. Before committing him, try Lyra’s Mark the road to extend fresh allies’ movement. Ivo can heal both wounded captains with one order. Use the company records at camp to change captains."},
 {"id":"pier_canto","title":"The narrow pier","chapter":5,"permadeath":false,"action_saves":true,"death_door":false,"flags":["canto","class_terrain"],"rules":"Bram has a javelin. The raider’s Casting axe can answer two tiles away. Open Enemy ranges to check how far the second archer reaches along the pier.","steps":"Ride two tiles south from the quay onto the first bridge tile. Throw at the raider two tiles farther south. After the exchange choose a blue retreat tile or hold the bridge."},
 {"id":"recall_patient","title":"One phase to bring Sera home","chapter":10,"permadeath":true,"action_saves":true,"death_door":true,"flags":["staff_arts","durability"],"rules":"Sera is downed with one phase remaining. Ivo can Recall her to a square next to him, using a Waymark charge.","steps":"Recall Sera to (2, 4). Lyra can carry her from (3, 4), or Esme can move to (2, 5) and heal her with Solace before ending the phase."},
 {"id":"three_staves","title":"Three staves at the gate","chapter":10,"permadeath":false,"action_saves":true,"death_door":false,"flags":["staff_arts","durability"],"rules":"Ivo carries Waymark, Esme carries Solace, and Galen carries Horizon. Each staff also retains its usual healing spell.","steps":"Use Ivo’s Recall on Sera and pick an arrival square beside him. Esme can Ward Lyra against magic. Galen can Warp Oren onto a free tile up to four spaces from himself. Each caster spends one staff use."},
 {"id":"vesper","title":"Sleep at Crown Approach","chapter":10,"permadeath":false,"action_saves":true,"death_door":false,"flags":["status_staves","durability"],"rules":"Ivo carries a Vesper staff. A hatchet fighter is two squares away, with Lyra next to him.","steps":"With Lyra, inspect the fighter’s counter. Cancel the attack. Have Ivo use Sleep, then inspect the same forecast. Leave the foe asleep through enemy phase to see when he wakes."},
 {"id":"lantern_staff","title":"A light over the ridge","chapter":20,"permadeath":false,"action_saves":true,"death_door":false,"flags":["fog","staff_arts","durability"],"rules":"Ivo carries a Lantern staff. Lyra is wounded beside him, and the raiders are still out of sight.","steps":"Select Ivo and choose Kindle light. Aim at (8, 4) to see how many squares it would reveal. Confirm to expose the crew beyond the ridge, or heal Lyra instead. The light lasts through enemy phase."},
 {"id":"charter_lanterns","title":"Two lights in the gallery","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","staff_arts","durability","tactical_rewind"],"rules":"Meret and Linnet carry Lantern staves into the Drowned Archive. The bowman is still out of sight across the intake.","steps":"Have Meret kindle (8, 4) to reveal the Gallery bow. Recall the phase and have Linnet kindle (9, 4) to compare the two gestures and the ground they reveal."},
 {"id":"charter_transfers","title":"Across the flooded stacks","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","staff_arts","durability","tactical_rewind"],"rules":"Meret’s Horizon staff can send Sable across the intake. Linnet has a Waymark staff to bring Sable back. The vault shutter overlooks the examiner’s stairs.","steps":"Use Meret’s Warp on Sable and land on (9, 16). Have Sable wait there to light the shutter. Then use Linnet’s Recall and choose (7, 18) to bring Sable back while the lamp stays lit."},
 {"id":"mirror_staff","title":"A false sentry at West Beacon","chapter":20,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","staff_arts","durability","tactical_rewind"],"rules":"Ivo holds the Mirror staff beside a wounded Lyra. The Torchrush crew is coming down the ridge.","steps":"Select Ivo and raise a decoy on (9, 4), then end the phase. The crew spends an attack breaking it. Use Phase recall before ending the phase to change the cast, or restart the setup to compare the full enemy turn with and without a decoy."},
 {"id":"charter_mirror","title":"A sentry made of light","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["fog","staff_arts","durability","tactical_rewind"],"rules":"Meret and Linnet carry Mirror staves. Lyra is wounded on the archive bridge and the Low stair sweep is coming up the gallery.","steps":"Choose Meret or Linnet, then raise a decoy at (8, 4). End the phase to draw the sweep’s attack. Use Phase recall before ending the phase to try the other Warden."},
 {"id":"beacon_scouting_ridge","title":"One step up the ridge","chapter":20,"permadeath":false,"action_saves":false,"death_door":true,"flags":["fog","high_ground"],"rules":"Tem has reached the foot of the ridge. Picket Chief Linn is six tiles from the crest.","steps":"Move Tem one square east onto the ridge to reveal the chief. Undo to move back down, or raise Tem’s lantern to look farther beyond the crest."},
 {"id":"discord_staff","title":"False colors in the archive","chapter":24,"permadeath":false,"action_saves":true,"death_door":false,"flags":["status_staves","durability"],"rules":"Ivo carries a Discord staff. The upper gallery reader has a bowman beside him.", "steps":"Cast Discord on the upper gallery reader. End the player phase and watch whom he attacks. Keep your own company back so the gallery bow stays the closest target."},
 {"id":"charter_binding","title":"Two signs in the archive","chapter":24,"permadeath":false,"action_saves":true,"death_door":false,"flags":["status_staves","durability","tactical_rewind"],"rules":"Meret carries Vigil beside the gallery bridge. Linnet is across the bridge with Discord.","steps":"Use Meret’s Freeze on the upper gallery reader or heal Lyra with the same staff. Across the bridge, use Linnet’s Discord on the gallery bow."},
 {"id":"bane_of_the_archive","title":"The Wane staff","chapter":24,"permadeath":false,"action_saves":true,"death_door":false,"flags":["status_staves","durability","tactical_rewind"],"rules":"Meret can lower the upper gallery reader’s maximum HP. Lyra is already Withered.","steps":"Cast Wither on the reader with Meret. Cast Restore on Lyra with Linnet to lift her cap. Healing can fill the new space."},
 {"id":"last_ward","title":"One breath in the gallery","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["last_ward","tactical_rewind"],"rules":"Meret has 4 HP. The Gallery bow can take one shot at her across the intake. Linnet is one tile away, just outside the bow’s reach.","steps":"End the player phase and watch Meret’s Last ward catch a lethal arrow. Heal her with Linnet on the next turn and move her out of range. Restart the setup with the same seed and switch Last ward off to compare."},
 {"id":"charter_triage","title":"Two patients at Scribe’s Close","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["durability","tactical_rewind"],"rules":"Sera fell by the bridge and Oren is down in the lane south of it. Meret and Linnet can reach them from where they stand.","steps":"Have Meret revive Sera one square east, then have Linnet revive Oren two squares west. Enable 3D battles and revised models to see their revival gestures."},
 {"id":"charter_recovery","title":"Back on their feet","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["durability","tactical_rewind"],"rules":"Meret is down beside Ivo. Linnet is in the lane two tiles west of Esme, who holds a Beacon staff.","steps":"Have Ivo revive Meret one tile east and Esme revive Linnet two tiles west. Use 3D battles and revised models to see how each Warden gets back up."},
 {"id":"charter_wards","title":"Two wards at Scribe’s Close","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["staff_arts","durability","tactical_rewind"],"rules":"Meret and Linnet carry Solace staves on opposite sides of the market. Their wards grant five resistance through the enemy phase.","steps":"Select Meret, open Staff invocation, and choose Ward Lyra. Then have Linnet ward Oren. Use 3D battles and revised models to see both gestures."},
 {"id":"herald_ward","title":"The wind at Scribe’s Close","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["staff_arts","durability","tactical_rewind"],"rules":"The Herald holds the market approach. Lyra is within reach of his Gale folio. Meret’s Solace staff can ward her.","steps":"Select Meret and choose Staff invocation → Ward Lyra. End the player phase to see the shield take part of the Herald’s spell."},
 {"id":"commons_staff","title":"The mill yard infirmary","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["staff_arts","durability"],"rules":"Ivo has two uses left on the Commons staff. Lyra and Oren are wounded by the cartway. Sera is wounded near the south crossing.","steps":"Select Ivo and preview Gather light. Spend both uses at the cartway, heal a single ally instead, or move south until all three are within three tiles of Ivo."},
 {"id":"mill_gather","title":"A blessing for the mill yard","chapter":22,"permadeath":false,"action_saves":true,"death_door":true,"flags":["staff_arts","durability","tactical_rewind"],"rules":"Meret and Linnet both carry a Commons staff. Either can heal the wounded by the cartway. With 3D battles on, the cast cuts to the Warden before the seals appear on the map.","steps":"Select Meret or Linnet and cast Gather light. Recall the phase to play the other blessing."},
 {"id":"latch_staff","title":"The petitioners’ gate","chapter":23,"permadeath":false,"action_saves":true,"death_door":true,"flags":["staff_arts","engineering","durability"],"rules":"Ivo begins two tiles from the petitioners’ gate, with one use left on the Latch staff. Lyra stands near the southern wall.","steps":"Select Ivo and use Release latch. Try reaching the upper flight through the new gap with Lyra. Restart and send Lyra to work the winch so Ivo can use the staff to heal her."},
 {"id":"rivet_staff","title":"One rivet in the archive","chapter":24,"permadeath":false,"action_saves":true,"death_door":true,"flags":["staff_arts","durability","convoy"],"rules":"Ivo has one use left on the Rivet staff. Lyra’s sword is worn, Sera’s longbow has broken, and Lyra is wounded.","steps":"Select Ivo and choose Mend gear. Compare using his charge to repair Lyra’s equipped sword, restoring Sera’s longbow in her field pack, or treating Lyra instead."},
 {"id":"briar_staff","title":"A hedge in the lane","chapter":21,"permadeath":false,"action_saves":true,"death_door":true,"flags":["staff_arts","durability","tactical_rewind"],"rules":"Meret and Linnet carry Briar staves. Lyra is one tile north of the clear ground between Meret and the East road raider.","steps":"Have Meret raise brambles one tile east, then move Lyra south and inspect the raider’s counter. Use Phase Recall to try Linnet’s cast or compare the same attack on bare ground."},
 {"id":"bitterreed","title":"A Bitterreed at Kingsroad","chapter":4,"permadeath":false,"action_saves":true,"death_door":false,"flags":["field_venom","durability"],"rules":"Sera carries a Bitterreed bow on the west causeway. Oren begins poisoned. Ivo carries a Mending staff.","steps":"Inspect Oren’s countdown. Have Ivo use Restore before ending the phase, or leave the venom active to see it take effect. Target the knight with Sera to see how the bow changes the forecast."},
 {"id":"shield_pair","title":"Two at the bridge","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["pair_up","partner_guard","handoffs"],"rules":"Oren and Lyra are side by side below the ford. Only one fighter can stand at the bridgehead.","steps":"Select Oren and use Assist an ally to pair up behind Lyra. Her defense rises by two. Move them as one formation. Use Brace together to have Oren intercept the next hit. Switch lead to give Oren an attack bonus, or separate onto an open bank. From beside Lyra, Ivo can also take over Oren’s formation."},
 {"id":"guard_meter","title":"Keep the shield ready","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["pair_up","partner_guard","guard_meter","handoffs"],"rules":"Lyra and Oren start paired at the bridge with two guard marks. Their next exchange will ready Oren’s shield.","steps":"Inspect Lyra’s guard meter. Attack the Crown scout to earn the third mark, then inspect the next counter forecast or end the phase. Try switching the lead to see how the marks reset."},
 {"id":"quay_armory","title":"The boatyard’s spare gear","chapter":17,"permadeath":false,"action_saves":true,"death_door":true,"flags":["convoy","field_armories"],"rules":"Sera starts at the Boatyard armory. The boatbuilder parts with one item for an ingot. The receipt can be used at the House of Measures.","steps":"Select Sera and visit the armory. Buy the Watchtower bow for Sera or take another item for an ally. Compare spending Sera’s first action on the purchase with sending her straight to the standard."},
 {"id":"last_edge","title":"One edge left at Cinderford","chapter":0,"permadeath":false,"action_saves":true,"death_door":false,"flags":["durability"],"rules":"Lyra faces a bridge raider with one use left on her dueling blade. Her basic sword is in reserve.","steps":"Select Lyra beside the raider and attack. The last strike spends the blade even on a miss. End the enemy phase to draw a company sword. Winning the map carries wear home to the smith."},
 {"id":"ford_relay","title":"Nell’s relay at Greywood","chapter":2,"permadeath":false,"action_saves":true,"death_door":false,"flags":["field_maneuvers","dance","trade_tonics","class_terrain"],"rules":"Sera has finished scouting and holds one tonic. Nell and Oren have reached her side.","steps":"Choose Nell and open Assist an ally. Dance for Sera to grant another move and action. Compare the Ranger’s movement across forest with the road, or have Oren push her to the edge of the trees."},
 {"id":"committed_losses","title":"Committed losses & legacies","chapter":2,"permadeath":true,"action_saves":true,"death_door":false,"flags":["section_restarts","reset_pressure","hard_campaign","death_legacies"],"rules":"Chapter 3 · Permadeath and action saves ON. Harder forces, death legacies, section restarts and reset preparation ON.","steps":"In Debug, test Oren falling to earn a legacy credit and an early volunteer. Test Lyra falling, then retry: return to chapter 1 with the loss and credit retained. Visit Campaign experiments at the war council to spend the credit."},
 {"id":"reset_pressure","title":"Enemies prepare after Lyra falls","chapter":0,"permadeath":false,"action_saves":true,"death_door":false,"flags":["reset_pressure"],"rules":"Cinderford · Permadeath OFF. Action saves and reset preparation ON. Lyra starts exposed at 1 HP.","steps":"End the phase with Lyra exposed on the bridge approach. Regroup and deploy. Enemies gain 2 HP and 1 attack, spend one tonic and give raiders up to one move. Retreat again to see two moves and empty tonic stocks."},
 {"id":"section_retreat","title":"Retreat with a permanent loss","chapter":5,"permadeath":true,"action_saves":true,"death_door":false,"flags":["section_restarts","reset_pressure","hard_campaign","death_legacies"],"rules":"Glass Harbor · Permadeath, action saves, section restarts, reset preparation, Hard forces and death legacies ON. Oren has fallen and earned one legacy credit.","steps":"Open the battle menu and choose War council (restart section). Read the company scenes and deploy at Kingsroad. Oren’s loss and the credit survive the return to Chapter 5. The new attempt adds one level of pressure."},
 {"id":"rescue","title":"Rescue at death’s door","chapter":0,"permadeath":true,"action_saves":true,"death_door":true,"flags":[],"rules":"Chapter 1 · Permadeath, action saves and death’s door ON. Lyra, Oren and Ivo begin together for rescue practice. Other experiments OFF.","steps":"In Debug, test Oren falling. Select Lyra, then Oren to rescue him. Select Ivo and heal the carried Oren. Carrying pauses the two-phase countdown; healing returns Oren to the field with his action spent."},
 {"id":"last_rescue","title":"Last chance rescue","chapter":0,"permadeath":true,"action_saves":true,"death_door":true,"flags":[],"rules":"Chapter 1 · Permadeath, action saves and death’s door ON. Oren is already down with one countdown tick left; Ivo has spent his action. Other experiments OFF.","steps":"Select Lyra, then adjacent Oren, and rescue him before ending the phase. Carrying pauses the countdown. Next turn, move Lyra west beside Ivo and heal Oren while he is carried. Restart this setup and end the first phase without rescuing him to compare the permanent loss."},
 {"id":"wounded_bridge","title":"One pace short of the bridge","chapter":0,"permadeath":false,"action_saves":true,"death_door":true,"flags":["wounded_movement","tactical_rewind"],"rules":"Oren has 8 of 32 HP. With Wounded movement on, he can reach the west bank but falls one tile short of the upper bridge. Ivo is next to him.","steps":"Select Oren to inspect his reach. Have Ivo heal him, then select Oren and move onto the upper bridge. Use Phase recall to compare saving the staff action and stopping at the bank."},
 {"id":"abbey_relief","title":"The last round at Hallow","chapter":3,"permadeath":true,"action_saves":true,"death_door":true,"release_rules":true,"flags":["hard_campaign","section_restarts"],"rules":"Hard with Permadeath on. Ivo and Sera have one phase left. Esme has time for one treatment. Lyra can finish the fight now and the company will carry both patients out.","steps":"Heal one patient with Esme, then end the phase. Finish Prior Ash with Lyra next turn. Check the memorial and the new recruit at Kingsroad. Compare with winning immediately."},
 {"id":"abbey_recovery","title":"The last round at Hallow with recovery","chapter":3,"permadeath":false,"action_saves":false,"death_door":true,"release_rules":true,"flags":["hard_campaign","tactical_rewind"],"rules":"Hard with Permadeath off. Ivo and Sera have one phase left. The same battle begins with Esme beside both patients and Lyra beside Prior Ash.","steps":"End the phase, then finish Prior Ash with Lyra. Check the company at Kingsroad. Compare the two patients’ return with The last round at Hallow."},
 {"id":"legacy_recruits","title":"Who answers the loss","chapter":3,"permadeath":true,"action_saves":true,"death_door":true,"flags":["section_restarts","death_legacies"],"rules":"Hallow Abbey · Permadeath, action saves, death’s door and death legacies ON. Ivo and Sera each have one phase ending left.","steps":"Select Esme and heal one patient before ending the phase. Move Lyra beside the other patient if you want to rescue both. Return to the war council to read any arrival scenes."},
 {"id":"sacrifice","title":"Sacrifice & recovery","chapter":0,"permadeath":false,"action_saves":true,"death_door":false,"flags":["hard_campaign","sacrifice_cost"],"rules":"Cinderford · Permadeath OFF. Action saves, Hard forces and sacrifice costs ON. Oren starts at 1 HP and the Ash guard is wounded.","steps":"End the phase. After Oren withdraws, move Sera to (4, 5) and target the Ash guard at (5, 6). The opening raises her forecast from 5 to 7 damage. Retreat and deploy to see Oren return with 4 HP missing and one tonic. Start this setup again and turn off Sacrifice costs & openings before ending the phase to compare."},
 {"id":"aqueduct_retry","title":"Rescue or retry at Old Aqueduct","chapter":7,"permadeath":false,"action_saves":true,"death_door":true,"flags":["hard_campaign","reset_pressure","sacrifice_cost"],"rules":"Old Aqueduct · Permadeath OFF. Hard forces, action saves, death’s door, reset preparation and sacrifice costs ON. Pressure starts at one.","steps":"Lyra and Tarin each have one phase ending left. Have Ivo heal Lyra and Oren carry Tarin to save both. To test the other outcome, end the phase and choose Regroup and retry. Deploy at Old Aqueduct again with injuries, pressure two, no enemy tonics and further raider movement."}
]

static func choices(game) -> Array:
 if game.content.chapters[0].get("field_setting","")=="storybook":
  var setups=FOLIO_SETUPS.duplicate()
  if has_opening_ink_fork(game):setups.push_front(FOLIO_OPENING_FORK)
  if has_runner_well(game):setups.push_front(FOLIO_RUNNER)
  if has_ink_eraser(game):setups.append(FOLIO_ERASER)
  if has_crooked_well(game):setups.append(FOLIO_CROOKED)
  if has_paper_door(game):setups.append(FOLIO_DOOR)
  if has_engravers_well(game):setups.append(FOLIO_ENGRAVER)
  if has_binding_well(game):setups.append(FOLIO_BINDING_LIGHT)
  if has_shared_ink(game):setups.append(FOLIO_BLUE_INK)
  if has_margin_engraver(game):setups.append(FOLIO_ESCORT)
  if has_fading_ink(game):setups.append(FOLIO_FADE)
  if has_return_well(game):setups.append(FOLIO_RETURN)
  if has_fold_passage(game):setups.append(FOLIO_FOLD_PASSAGE)
  if has_forked_ink(game):setups.append(FOLIO_FORK)
  if has_ink_tide(game):setups.append(FOLIO_TIDE)
  if has_ink_seal(game):setups.append(FOLIO_SEAL)
  if has_endpaper(game):setups.append(FOLIO_ENDPAPER)
  if has_cover(game):setups.push_front(FOLIO_COVER)
  if has_endpaper_seam(game):setups.push_front(FOLIO_SEAM)
  if has_rubbing(game):setups.push_front(FOLIO_RUBBING)
  if has_paired_door(game):setups.push_front(FOLIO_PAIRED_DOOR)
  if has_rewrite_well(game):setups.push_front(FOLIO_REWRITE)
  if has_printers_proof(game):setups.push_front(FOLIO_PROOF)
  return setups
 return SETUPS+[GREYWOOD_RAIN,GREYWOOD_ENEMY_SCOUT,GREYWOOD_ENEMY_SEARCH] if has_greywood_rain(game) else SETUPS

static func has_greywood_rain(game) -> bool:
 var index: int=GREYWOOD_RAIN.chapter
 if game.authored_chapters.size()<=index:return false
 var level: Dictionary=game.authored_chapters[index]
 var rain: Dictionary=level.get("rain",{})
 if level.place!="Greywood" or level.deployment<4 or level.map.size()!=22 or level.map[0].length()!=30:return false
 if rain.get("first")!=2 or rain.get("length")!=3 or not rain.get("shrouds_sight",false):return false
 if not GREYWOOD_RAIN_COMPANY.keys().all(func(id):return game.recruit_templates.get(id,{}).get("join",99)<=index):return false
 return level.enemies.any(func(enemy):return enemy.get("name")=="Creek watch" and game.Winch.point(enemy.position)==Vector2i(27,8))

static func has_ink_eraser(game) -> bool:
 var level=game.content.chapters[0]
 return level.get("field_setting","")=="storybook" and level.get("deployment",0)==4 and level.get("site_scenes",[]).any(func(site):
  return site.id=="upper_ink" and site.get("floodgate",{}).get("eraser","")=="Rubric guard" and game.Winch.point(site.position)==Vector2i(13,8))

static func has_margin_engraver(game) -> bool:
 if game.content.chapters.size()<2:return false
 var level=game.content.chapters[1]
 return level.get("field_setting","")=="storybook" and level.get("deployment",0)==4 and level.get("site_scenes",[]).any(func(site):
  return site.id=="margin_engraver" and site.has("escort") and game.Civilians.point(site.position)==Vector2i(23,17) and game.Civilians.point(site.escort.shelter)==Vector2i(29,17))

static func has_fading_ink(game) -> bool:
 if game.content.chapters.size()<2:return false
 var level=game.content.chapters[1]
 if level.get("field_setting","")!="storybook" or level.deployment!=4:return false
 return level.get("site_scenes",[]).any(func(site):
  return site.id=="seam_nib" and site.get("floodgate",{}).get("ink_turns",0)==2 and game.Winch.point(site.position)==Vector2i(24,10))

static func has_return_well(game) -> bool:
 if not has_fading_ink(game):return false
 var level=game.content.chapters[1]
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 var points=RETURN_WELL_COMPANY.values()+[Vector2i(22,9)]
 if not points.all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 return level.site_scenes.any(func(site):
  return site.id=="seam_nib" and game.Winch.has_return_well(site) and game.Winch.far_bank(site)==RETURN_WELL_COMPANY.lyra)

static func has_crooked_well(game) -> bool:
 var level: Dictionary=game.authored_chapters[0]
 var well=level.get("site_scenes",[]).filter(func(site):return site.id=="crooked_well")
 if well.is_empty() or level.deployment!=4 or not level.enemies.any(func(unit):return unit.name=="Upper margin watch"):return false
 if not FOLIO_COMPANY.keys().all(func(member):return game.recruit_templates.get(member,{}).get("join",99)==0):return false
 if not CROOKED_PLACEMENT.values().all(func(tile):
  return Rect2i(0,0,level.map[0].length(),level.map.size()).has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 var site=well[0]
 return site.get("floodgate",{}).get("jog",0)==1 and game.Winch.point(site.position)==CROOKED_PLACEMENT.oren and game.Winch.far_bank(site)==Vector2i(17,13)

static func has_paper_door(game) -> bool:
 if not has_crooked_well(game):return false
 var level=game.content.chapters[0]
 if not level.enemies.any(func(foe):return foe.name=="Page cutter"):return false
 var bounds=Rect2i(Vector2i.ZERO,Vector2i(level.map[0].length(),level.map.size()))
 if not DOOR_PLACEMENT.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 return level.get("site_scenes",[]).any(func(site):
  return game.Winch.paper_door(level,site) and game.Winch.point(site.position)==DOOR_PLACEMENT.oren and game.Winch.point(site.opens_tile)==Vector2i(11,13))

static func has_engravers_well(game) -> bool:
 var level: Dictionary=game.authored_chapters[0]
 if level.get("field_setting","")!="storybook" or level.deployment!=4:return false
 if not ENGRAVER_PLACEMENT.keys().all(func(id):return game.recruit_templates.get(id,{}).get("join",99)==0):return false
 var bounds=Rect2i(Vector2i.ZERO,Vector2i(level.map[0].length(),level.map.size()))
 if not ENGRAVER_PLACEMENT.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 if not level.enemies.any(func(foe):return foe.name=="Upper margin watch" and game.Winch.point(foe.position)==Vector2i(19,6)):return false
 return level.site_scenes.any(func(site):
  var gate=site.get("floodgate",{})
  return site.id=="engravers_well" and game.Winch.point(site.position)==ENGRAVER_PLACEMENT.oren and gate.get("ink_turns",0)==2 and gate.get("light_radius",0)>=4)

static func has_binding_well(game) -> bool:
 var level: Dictionary=game.authored_chapters[0]
 if level.get("field_setting","")!="storybook" or level.deployment!=4:return false
 if not BINDING_PLACEMENT.keys().all(func(id):return game.recruit_templates.get(id,{}).get("join",99)==0):return false
 var bounds=Rect2i(Vector2i.ZERO,Vector2i(level.map[0].length(),level.map.size()))
 if not BINDING_PLACEMENT.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 return level.site_scenes.any(func(site):
  return site.id=="binding_ink" and game.Winch.point(site.position)==BINDING_PLACEMENT.oren and site.get("floodgate",{}).get(game.Winch.SCOUT_LANDING,false))

static func has_shared_ink(game) -> bool:
 if not has_crooked_well(game):return false
 var level=game.authored_chapters[0]
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 if not INK_PLACEMENT.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 var wells=level.get("site_scenes",[]).filter(func(site):return site.get("floodgate",{}).get("ink_supply","")=="Blue ink")
 return wells.size()==2 and wells.map(func(site):return game.Winch.point(site.position)).has(INK_PLACEMENT.oren) and wells.map(func(site):return game.Winch.point(site.position)).has(INK_PLACEMENT.lyra)

static func has_fold_passage(game) -> bool:
 var index: int=FOLIO_FOLD_PASSAGE.chapter
 if game.authored_chapters.size()<=index:return false
 var level: Dictionary=game.authored_chapters[index]
 if level.get("field_setting","")!="storybook" or level.deployment!=4:return false
 if not FOLIO_COMPANY.keys().all(func(id):return game.recruit_templates.get(id,{}).get("join",99)<=index):return false
 var bounds=Rect2i(Vector2i.ZERO,Vector2i(level.map[0].length(),level.map.size()))
 if not FOLD_PASSAGE_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 var wells={}
 for site in level.site_scenes:
  if site.has("floodgate"):wells[site.id]=site
 if not wells.has("fold_bank_ink") or not wells.has("fold_ledge_ink") or not wells.has("upper_well"):return false
 var bank: Dictionary=wells.fold_bank_ink
 var ledge: Dictionary=wells.fold_ledge_ink
 return game.Winch.point(bank.position)==FOLD_PASSAGE_COMPANY.oren and game.Winch.far_bank(bank)==game.Winch.point(ledge.position)

static func has_forked_ink(game) -> bool:
 if not has_fold_passage(game):return false
 var level=game.authored_chapters[FOLIO_FORK.chapter]
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 if not FOLIO_FORK_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 var well=FOLIO_FORK_COMPANY.oren
 var routes=level.site_scenes.filter(func(site):
  return site.get("floodgate",{}).get("ink_supply","")=="Fold ink" and game.Winch.point(site.position)==well)
 return routes.size()==2 and level.site_scenes.any(func(site):return site.id=="fork_entry_ink" and site.has("floodgate") and game.Winch.far_bank(site)==well)

static func has_ink_tide(game) -> bool:
 var index: int=FOLIO_TIDE.chapter
 if game.authored_chapters.size()<=index:return false
 var level: Dictionary=game.authored_chapters[index]
 if not game.Flood.is_ink(level) or level.deployment!=4:return false
 if not TIDE_COMPANY.keys().all(func(id):return game.recruit_templates.get(id,{}).get("join",99)<=index):return false
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 if not TIDE_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 if not level.site_scenes.any(func(site):return site.id=="upper_well" and site.has("floodgate")):return false
 return game.Flood.stop_position(level)==TIDE_COMPANY.sera and TIDE_COMPANY.oren in game.Flood.points(level.flood)

static func has_ink_seal(game) -> bool:
 var index: int=FOLIO_SEAL.chapter
 if game.authored_chapters.size()<=index:return false
 var level=game.authored_chapters[index]
 if level.get("field_setting","")!="storybook" or level.deployment!=4:return false
 if not SEAL_COMPANY.keys().all(func(id):return game.recruit_templates.get(id,{}).get("join",99)<=index):return false
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 if not (SEAL_COMPANY.values()+[Vector2i(10,10),Vector2i(11,10)]).all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 return level.get("site_scenes",[]).any(func(site):return site.id=="margin_printer_seal" and site.get(game.InkSeals.FIELD,false) and game.InkSeals.point(site)==Vector2i(10,10)) and level.enemies.any(func(enemy):return enemy.name=="Black nib guard")

static func has_endpaper(game) -> bool:
 var index: int=FOLIO_ENDPAPER.chapter
 if game.authored_chapters.size()<=index:return false
 var level: Dictionary=game.authored_chapters[index]
 if level.get("field_setting","")!="storybook" or level.deployment!=4:return false
 if not ENDPAPER_COMPANY.keys().all(func(id):return game.recruit_templates.get(id,{}).get("join",99)<=index):return false
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 if not ENDPAPER_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 return level.site_scenes.any(func(site):return site.id=="endpaper_well" and site.has("floodgate") and game.Winch.point(site.position)==ENDPAPER_COMPANY.oren)

static func has_opening_ink_fork(game) -> bool:
 var level=game.authored_chapters[0]
 var wells=level.get("site_scenes",[]).filter(func(site):
  return site.id in ["blotted_line","grove_line"] and game.Winch.point(site.position)==Vector2i(7,10))
 return level.get("field_setting","")=="storybook" and wells.size()==2 and level.get("deployment_positions",[]).any(func(tile):
  return game.Winch.point(tile)==Vector2i(6,10))

static func has_runner_well(game) -> bool:
 var level=game.content.chapters[0]
 if level.get("field_setting","")!="storybook" or level.deployment!=4:return false
 if not FOLIO_COMPANY.keys().all(func(member):return game.recruit_templates.get(member,{}).get("join",-1)==0):return false
 if game.recruit_templates.ivo.job!="Warden" or level.map.size()<13 or level.map[12].length()<8:return false
 if level.map[12][6] in ["#","~"] or level.map[12][7] in ["#","~"]:return false
 return level.get("site_scenes",[]).any(func(site):return site.id=="blotted_line" and game.Winch.point(site.position)==Vector2i(7,10))

static func has_cover(game) -> bool:
 if game.authored_chapters.size()<=FOLIO_COVER.chapter:return false
 var level=game.authored_chapters[FOLIO_COVER.chapter]
 if level.title!="The Unbound Cover" or level.deployment!=COVER_COMPANY.size():return false
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 if not COVER_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 if not COVER_COMPANY.keys().all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=FOLIO_COVER.chapter):return false
 var wells=level.get("site_scenes",[]).filter(func(site):return site.get("floodgate",{}).get("ink_supply","")=="Copper ink")
 return wells.any(func(site):return game.Winch.point(site.position)==COVER_COMPANY.oren) and wells.any(func(site):return game.Winch.point(site.position)==COVER_COMPANY.lyra)

static func has_paired_door(game) -> bool:
 if not has_cover(game):return false
 var level=game.authored_chapters[FOLIO_PAIRED_DOOR.chapter]
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 if not PAIRED_DOOR_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 return level.get("site_scenes",[]).any(func(site):
  return site.id=="compositor_door" and site.get(game.Winch.TWO_SIDED_DOOR,false) and game.Winch.paper_door(level,site) and game.Winch.door_end(site)==PAIRED_DOOR_COMPANY.oren)

static func has_rubbing(game) -> bool:
 if not has_cover(game):return false
 var level=game.authored_chapters[FOLIO_RUBBING.chapter]
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 if not RUBBING_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 var sites=level.get("site_scenes",[])
 return sites.any(func(site):return site.id=="scribes_rubbing" and game.Winch.point(site.position)==RUBBING_COMPANY.ivo) and sites.any(func(site):
  return site.id=="rubbing_well" and site.has("floodgate") and game.Winch.point(site.position)==RUBBING_COMPANY.oren+Vector2i.RIGHT and site.get(game.Winch.DISCOVER_FROM,"")=="scribes_rubbing")

static func has_printers_proof(game) -> bool:
 if not has_paired_door(game) or game.recruit_templates.sera.weapon!="bow":return false
 var level=game.authored_chapters[FOLIO_PROOF.chapter]
 if level.objective!="boss" or level.enemies.is_empty():return false
 if game.Winch.point(level.enemies[0].position)!=PROOF_BINDER or level.enemies[0].name!="The Binder":return false
 var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
 var tiles=PROOF_COMPANY.values()+[PROOF_COMPOSITOR+Vector2i.DOWN]
 if not tiles.all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
 if level.enemies.any(func(foe):return game.Winch.point(foe.position) in tiles):return false
 if not level.enemies.any(func(foe):
  return game.Winch.point(foe.position)==PROOF_COMPOSITOR and foe.get("safe_conduct_event","")=="compositor_proof" and foe.item=="mothlight"):return false
 return level.site_scenes.any(func(site):return site.id=="clasp_well" and site.has("floodgate"))

static func has_rewrite_well(game) -> bool:
 if not has_opening_ink_fork(game) or "oren" not in game.content.get("opening_company",[]):return false
 var level=game.authored_chapters[0]
 if level.deployment_positions.any(func(tile):return game.Winch.point(tile)==Vector2i(7,10)):return false
 return level.site_scenes.any(func(site):return site.id=="blotted_line" and game.Winch.rewritable(level,site))

static func has_endpaper_seam(game) -> bool:
 if not has_endpaper(game) or not has_cover(game):return false
 var token=game.Outcomes.token(FOLIO_ENDPAPER.chapter,"endpaper_inscription")
 var approach=game.forward_approach(game.content.chapters[FOLIO_SEAM.chapter],[token],token)
 return not approach.is_empty() and approach.positions.map(game.Winch.point)==[Vector2i(23,15),Vector2i(24,15)]

static func chapter_for(game,setup: Dictionary) -> int:
 if setup.id in ["sun_two_stairs","sun_ring_drainage","sun_service_steam","sun_engine_anchors"] and game.content.chapters.size()>11 and game.content.chapters[11].place=="The Sun Engine":
  return 11
 return int(setup.chapter)

static func start(game,id: String,seed_value: int) -> bool:
 var matches=(FOLIO_SETUPS+[FOLIO_OPENING_FORK,FOLIO_REWRITE,FOLIO_RUNNER,FOLIO_ESCORT,FOLIO_ERASER,FOLIO_FADE,FOLIO_RETURN,FOLIO_FOLD_PASSAGE,FOLIO_FORK,FOLIO_TIDE,FOLIO_SEAL,FOLIO_ENDPAPER,FOLIO_COVER,FOLIO_SEAM,FOLIO_PAIRED_DOOR,FOLIO_PROOF,FOLIO_RUBBING,FOLIO_CROOKED,FOLIO_DOOR,FOLIO_ENGRAVER,FOLIO_BINDING_LIGHT,FOLIO_BLUE_INK,GREYWOOD_RAIN,GREYWOOD_ENEMY_SCOUT,GREYWOOD_ENEMY_SEARCH]+SETUPS).filter(func(setup):return setup.id==id)
 var creek_study=id in [GREYWOOD_RAIN.id,GREYWOOD_ENEMY_SCOUT.id,GREYWOOD_ENEMY_SEARCH.id]
 if id==FOLIO_OPENING_FORK.id and not has_opening_ink_fork(game):return false
 if id==FOLIO_REWRITE.id and not has_rewrite_well(game):return false
 if matches.is_empty():return false
 var setup=matches[0]
 if id==FOLIO_CROOKED.id and not has_crooked_well(game):return false
 if id==FOLIO_DOOR.id and not has_paper_door(game):return false
 if id==FOLIO_ENGRAVER.id and not has_engravers_well(game):return false
 if id==FOLIO_BINDING_LIGHT.id and not has_binding_well(game):return false
 if id==FOLIO_BLUE_INK.id and not has_shared_ink(game):return false
 if id==FOLIO_FORK.id and not has_forked_ink(game):return false
 if id==FOLIO_TIDE.id and not has_ink_tide(game):return false
 if id==FOLIO_SEAL.id and not has_ink_seal(game):return false
 if id==FOLIO_ENDPAPER.id and not has_endpaper(game):return false
 if id==FOLIO_COVER.id and not has_cover(game):return false
 if id==FOLIO_SEAM.id and not has_endpaper_seam(game):return false
 if id==FOLIO_RUBBING.id and not has_rubbing(game):return false
 if id==FOLIO_PAIRED_DOOR.id and not has_paired_door(game):return false
 if id==FOLIO_PROOF.id and not has_printers_proof(game):return false
 if id==FOLIO_RUNNER.id and not has_runner_well(game):return false
 if id in [FOLIO_ESCORT.id,FOLIO_FADE.id,FOLIO_RETURN.id,FOLIO_FOLD_PASSAGE.id]:
  if not FOLIO_COMPANY.keys().all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  if id==FOLIO_ESCORT.id and not has_margin_engraver(game):return false
  if id==FOLIO_FADE.id and not has_fading_ink(game):return false
  if id==FOLIO_RETURN.id and not has_return_well(game):return false
  if id==FOLIO_FOLD_PASSAGE.id and not has_fold_passage(game):return false
 if setup in FOLIO_SETUPS or id==FOLIO_ERASER.id:
  var level=game.content.chapters[0]
  if id==FOLIO_ERASER.id and not has_ink_eraser(game):return false
  if level.get("field_setting","")!="storybook" or level.title!="The Unwritten Road" or level.deployment!=4:return false
  if not FOLIO_COMPANY.keys().all(func(member):return game.recruit_templates.get(member,{}).get("join",-1)==0):return false
  if not level.get("site_scenes",[]).any(func(entry):return entry.id=="upper_ink" and entry.has("floodgate") and game.Winch.point(entry.position)==Vector2i(13,8)):return false
  if not level.enemies.any(func(unit):return unit.name=="Red ink keeper"):return false
  if id=="folio_wall_sight" and (level.map.size()<15 or level.map[0].length()<13 or level.map[13][11]!="#" or not level.enemies.any(func(unit):return unit.name=="Page cutter")):return false
 var setup_chapter=chapter_for(game,setup)
 if setup_chapter!=setup.chapter:setup=setup.merged({"chapter":setup_chapter},true)
 if game.content.chapters.size()<=setup.chapter:return false
 if id in ["needle_catwalk_fog","needle_nightfall"]:
  var level: Dictionary=game.content.chapters[setup.chapter]
  if level.place!="Needle Weir" or level.deployment<NEEDLE_SCOUTS.size():return false
  if id=="needle_nightfall" and not level.has("nightfall_turn"):return false
  if not NEEDLE_SCOUTS.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
  if not NEEDLE_SCOUTS.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
  if not level.site_scenes.any(func(site):return site.id=="catwalk_shutter" and site.get("signal_light",false) and game.Winch.point(site.position)==NEEDLE_SCOUTS.oren):return false
  if not level.enemies.any(func(foe):return foe.name=="Sluice marksman"):return false
 if id=="valley_abbey_horn":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Valley war table" or level.map.size()!=23 or level.map[0].length()!=34 or level.deployment<VALLEY_COMPANY.size():return false
  if not VALLEY_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="abbey_horn" and site.stop_reserve=="Northern road lancers"):return false
  if not level.enemies.any(func(enemy):return enemy.name=="Causeway bow"):return false
 if id=="council_terraces":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Council War Table" or level.map.size()!=28 or level.map[0].length()!=42 or level.deployment<COUNCIL_COMPANY.size():return false
  if not COUNCIL_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.enemies.any(func(enemy):return enemy.name=="Terrace watch"):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="terrace_bell"):return false
 if id in ["council_north_saddle","council_two_approaches"]:
  var level=game.content.chapters[setup.chapter]
  var approach=level.get("forward_approach",{})
  if level.place!="Council War Table" or level.deployment!=COUNCIL_COMPANY.size():return false
  if approach.get("token")!=game.Outcomes.token(setup.chapter-1,"kes") or not approach.get("seen",false):return false
  if not COUNCIL_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="council_two_approaches":
   var pilot_token=level.get("additional_approaches",[]).filter(func(route):return route.name=="Pilots’ landing")
   if pilot_token.size()!=1:return false
 if id in ["council_abbey_medicine","council_infirmary_order"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Council War Table" or level.map.size()!=28 or level.map[0].length()!=42 or level.deployment<COUNCIL_MEDICINE_COMPANY.size():return false
  if not COUNCIL_MEDICINE_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not game.SupplyPosts.sites(level).any(func(site):return site.id=="abbey_medicine" and game.SupplyPosts.point(site)==Vector2i(18,7) and site.supply_post.raider=="North signal company"):return false
  if id=="council_infirmary_order" and not level.get("opening_supply_raids",{}).has("abbey_medicine"):return false
 if id in ["council_pilots_ferry","council_stolen_towpath"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Council War Table" or level.deployment<COUNCIL_FERRY_COMPANY.size():return false
  if not COUNCIL_FERRY_COMPANY.keys().all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  if not game.Ferries.sites(level).any(func(site):
   return site.id=="pilots_ferry" and game.Ferries.berths(site)==[Vector2i(29,21),Vector2i(29,16)] and site.ferry.get("launch",{}).get("seen",false)):return false
  if id=="council_stolen_towpath":
   var raid=game.Outcomes.token(setup.chapter-1,"@raid_counterproof_box")
   var approach=game.ReserveOrders.alternate_arrival(level,"East terrace outriders",[raid])
   if approach.is_empty() or game.Winch.point(approach.position)!=Vector2i(31,21):return false
 if id in ["council_countermarch","council_ceasefire"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Council War Table" or level.deployment<COUNTERMARCH_COMPANY.size():return false
  if not COUNTERMARCH_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if level.enemies[0].get("ai","")!="retake" or game.Winch.point(level.objective_position)!=Vector2i(37,3):return false
  if id=="council_ceasefire":
   var truce=level.get("commander_truce",{})
   if truce.get("token")!=game.Outcomes.token(setup.chapter-1,"roll_call") or not truce.get("seen",false):return false
   if game.standard_tiles(level).size()!=2 or game.Winch.point(level.enemies[0].position)!=Vector2i(34,9) or level.map[9][35] in ["#","~"]:return false
 if id=="aqueduct_sluice" and (game.Flood.stop_scene(game.content.chapters[setup.chapter])!="upper_sluice" or game.content.chapters[setup.chapter].deployment<4 or game.recruit_templates.get("petra",{}).get("join",99)>setup.chapter or game.recruit_templates.get("bram",{}).get("join",99)>setup.chapter):return false
 if id=="aqueduct_guide_stair":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Old Aqueduct" or level.deployment!=6 or game.Flood.stop_scene(level)!="upper_sluice":return false
  if not ["lyra","bram","ivo","oren","sera","petra"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  var route=game.forward_approach(level,[game.Outcomes.token(setup.chapter-1,"ravine_recall")])
  if route.is_empty() or route.positions.map(game.Winch.point)!=[Vector2i(14,13),Vector2i(15,13)]:return false
  if not level.get("promised_bridges",[]).any(func(span):return span.token==game.Outcomes.token(setup.chapter-1,"embassy_road_camp") and game.Winch.point(span.position)==Vector2i(18,16)):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="cistern_tally" and game.Winch.point(site.position)==Vector2i(16,12)):return false
 if id=="aqueduct_cistern":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Old Aqueduct" or level.deployment<4:return false
  if game.Flood.stop_scene(level)!="upper_sluice" or not level.get("site_scenes",[]).any(func(site):return site.id=="cistern_tally"):return false
  if not ["lyra","petra","bram","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
 if id=="aqueduct_tailrace":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Old Aqueduct" or level.map.size()!=22 or level.map[0].length() not in [29,36] or level.deployment<4:return false
  if not ["petra","bram","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("promised_bridges",[]).any(func(bridge):return bridge.token==game.Outcomes.token(setup.chapter-1,"embassy_road_camp")):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="inspection_mark"):return false
 if id=="aqueduct_overflow":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Old Aqueduct" or level.map.size()!=22 or level.map[0].length()!=36 or level.deployment<4:return false
  if not ["petra","bram","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="overflow_winch" and site.has("floodgate")):return false
 if id=="starfall_accounts":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Starfall" or level.deployment!=6:return false
  if not ["lyra","oren","sera","ivo","noor","galen"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  var accounts=["inspection_mark","basin_ledger"].map(func(event):return game.Outcomes.token(setup.chapter-1,event))
  var routes=game.forward_approaches(level,accounts)
  if routes.size()!=2:return false
  var sites=level.get("site_scenes",[])
  if not ["east_grille","mirror_log","dispatch_gate","dispatch_register"].all(func(key):return sites.any(func(site):return site.id==key)):return false
 if id in ["starfall_bell","starfall_east_grille","starfall_apprentice_stair","starfall_dispatch"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Starfall" or level.deployment<4:return false
  if not ["lyra","noor","galen","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var sites=level.get("site_scenes",[])
  if id=="starfall_bell" and not sites.any(func(site):return site.id=="calibration_bell" and game.Bells.point(site)==Vector2i(15,3) and site.has("siege")):return false
  if id=="starfall_apprentice_stair":
   if level.deployment!=6 or level.get("boss")!="Astrologer Sen":return false
   if not level.get("ally_talks",[]).any(func(talk):return talk.id=="apprentice_stair" and talk.members==["noor","galen"]):return false
   if not ["oren","ivo"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="starfall_east_grille":
   if not sites.any(func(site):return site.id=="east_grille" and Vector2i(site.position[0],site.position[1])==Vector2i(22,6) and site.has("opens_tile") and Vector2i(site.opens_tile[0],site.opens_tile[1])==Vector2i(22,4)):return false
   if not sites.any(func(site):return site.id=="mirror_log" and Vector2i(site.position[0],site.position[1])==Vector2i(23,3)):return false
  if id=="starfall_dispatch":
   if level.map.size()<22 or level.map[0].length()<36:return false
   if not sites.any(func(site):return site.id=="dispatch_gate" and game.Winch.point(site.position)==Vector2i(28,11) and site.has("opens_tile") and game.Winch.point(site.opens_tile)==Vector2i(29,11)):return false
   if not sites.any(func(site):return site.id=="dispatch_register" and game.Winch.point(site.position)==Vector2i(33,12)):return false
 if id=="reddeep_post_road":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Reddeep" or level.deployment!=6 or not game.Flood.is_steam(level):return false
  if not ["lyra","bram","sera","ivo","hale","yuna"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  var records=["@ally_talk_apprentice_stair","dispatch_register","mirror_log"].map(func(event):return game.Outcomes.token(setup.chapter-1,event))
  if game.forward_approaches(level,records).size()!=2:return false
  if game.Outcomes.promised_bridge_at(level,records,Vector2i(25,16)).is_empty():return false
  var sites=level.get("site_scenes",[])
  if not ["intake_clapper","vent_crew","furnace_anchor","quench_relief_valve"].all(func(key):return sites.any(func(site):return site.id==key)):return false
 if id in ["reddeep_quench","reddeep_vent_crew","reddeep_steam","reddeep_washhouse","reddeep_armory"]:
  var level=game.authored_chapters[setup.chapter] if id=="reddeep_steam" else game.content.chapters[setup.chapter]
  if level.place!="Reddeep" or level.deployment<4:return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="quench_workers" and site.has("escort")):return false
  if not ["lyra","bram","hale","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="reddeep_steam" and (game.Flood.stop_position(level)!=Vector2i(17,11) or not game.Flood.is_steam(level) or not level.has("opening_hazard")):return false
  if id=="reddeep_armory" and not game.Armory.sites(level).any(func(site):return site.get(game.Winch.DISCOVER_FROM,"")=="smelters_pay_plate" and game.Armory.point(site)==Vector2i(4,2)):return false
  if id=="reddeep_vent_crew":
   if level.map.size()!=22 or level.map[0].length() not in [30,36]:return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="intake_clapper" and site.get("stop_reserve")=="Slag-yard patrol"):return false
   if not level.get("promised_bridges",[]).any(func(bridge):return bridge.token==game.Outcomes.token(setup.chapter-1,"mirror_log")):return false
  if id=="reddeep_washhouse":
   if level.map.size()!=22 or level.map[0].length()!=36:return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="washhouse_shutter" and site.has("opens_tile") and game.Winch.point(site.opens_tile)==Vector2i(29,16)):return false
   if not level.get("site_scenes",[]).any(func(site):
    var refuge=site.get("escort",{}).get("refuge",{})
    return site.id=="vent_crew" and refuge.has("position") and game.Civilians.point(refuge.position)==Vector2i(33,16)):return false
 if id=="reddeep_buried_cache":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Reddeep" or level.deployment<4:return false
  if not ["lyra","nell","hale","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not game.Treasure.buried_caches(level).any(func(cache):return cache.id=="ash_yard_pay" and game.Winch.point(cache.position)==Vector2i(10,18)):return false
 if id in ["crown_west_road","crown_coal_cart"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Crown Approach" or level.deployment!=GARDEN_COMPANY.size() or not level.get("fog_enabled",false):return false
  if not GARDEN_COMPANY.all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var crossing=game.Outcomes.token(9,"quench_workers")
  if game.Outcomes.promised_bridge_at(level,[crossing],Vector2i(8,12)).is_empty():return false
  var event="vent_crew" if id=="crown_west_road" else "@refuge_vent_crew"
  var tokens=[game.Outcomes.token(9,"ash_yard_pay"),game.Outcomes.token(9,event)]
  if game.forward_approaches(level,tokens).size()!=(1 if id=="crown_west_road" else 2):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="scullery_lamp"):return false
  if game.ReserveOrders.alternate_arrival(level,"Outer palace relief",tokens).is_empty()!=(id=="crown_coal_cart"):return false
 if id=="reddeep_wage_ledger":
  var level=game.content.chapters[setup.chapter]
  var token=game.Outcomes.token(setup.chapter-1,"ash_yard_pay")
  if level.place!="Crown Approach" or level.deployment!=GARDEN_COMPANY.size():return false
  if game.forward_approach(level,[token],token).is_empty():return false
  if not GARDEN_COMPANY.all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
 if id in ["crown_service_moat","crown_night_larder","crown_reflector","crown_ash_stair"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Crown Approach" or level.deployment<4:return false
  if not ["lyra","sera","elian","rhea"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="crown_service_moat" and not level.get("promised_bridges",[]).any(func(bridge):return bridge.token==game.Outcomes.token(9,"quench_workers")):return false
  if id=="crown_night_larder":
   if level.map.size()!=22 or level.map[0].length()!=32:return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="scullery_shutter" and game.Winch.point(site.position)==Vector2i(24,13)):return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="night_larder" and game.Winch.point(site.position)==Vector2i(25,9) and site.get("refill_tonics",false)):return false
  if id=="crown_reflector" and not game.Fog.reflectors(level).any(func(site):return site.id=="garden_reflector" and game.Winch.point(site.position)==Vector2i(7,10)):return false
  if id=="crown_ash_stair" and not level.get("ally_talks",[]).any(func(talk):
   var place=talk.get("rendezvous",{})
   return talk.id=="ash_stair" and talk.members==["elian","rhea"] and not place.is_empty() and game.Winch.point(place.position)==Vector2i(8,5)):return false
 if id=="sun_two_stairs":
  var level=game.content.chapters[setup.chapter]
  if level.place!="The Sun Engine" or level.deployment!=6 or not game.Flood.is_steam(level):return false
  if not ["lyra","ivo","oren","sera","rhea","noor"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  if game.content.chapters[10].place!="Crown Approach" or game.content.chapters[9].place!="Reddeep":return false
  var tokens=["night_larder","@ally_talk_ash_stair","@exchange_commander_rhea","@safe_conduct_larder_guard"].map(func(event):return game.Outcomes.token(10,event))
  if game.forward_approaches(level,tokens).size()!=2 or game.Anchors.sites(level).size()!=2:return false
  if game.Outcomes.promised_bridge_at(level,tokens,Vector2i(25,17)).is_empty():return false
  if game.ReserveOrders.alternate_arrival(level,"Boiler relief",tokens).is_empty():return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="drainage_signal" and site.get("stop_reserve")=="Anchor detail"):return false
 if id in ["sun_ring_drainage","sun_service_steam","sun_engine_anchors"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="The Sun Engine" or level.deployment<4:return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="drainage_signal" and site.get("stop_reserve","")=="Anchor detail"):return false
  if not ["lyra","rhea","oren","noor"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="sun_engine_anchors":
   if level.get("anchor_network","")!="sun_engine" or level.map.size()!=25 or level.map[0].length()!=36:return false
   var points=game.Anchors.sites(level).map(func(site):return game.Winch.point(site.position))
   if not Vector2i(10,1) in points or not Vector2i(11,11) in points:return false
  if id=="sun_service_steam":
   if level.map.size()!=25 or level.map[0].length()!=36:return false
   if not game.Flood.is_steam(level) or game.Flood.stop_scene(level)!="bleeder_wheel":return false
   if not level.get("promised_bridges",[]).any(func(bridge):return bridge.token==game.Outcomes.token(10,"night_larder")):return false
 if id=="lowwater_allied_reserve":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Lowwater Camp" or level.deployment<4:return false
  if not level.get("ally_reserves",[]).any(func(order):return order.recruit=="recruit_sable" and order.get("signal","")=="ferry_painter"):return false
 if id in ["lowwater_levee","lowwater_pump_yard","lowwater_enemy_gear","lowwater_steal_baggage"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Lowwater Camp" or level.deployment<4:return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="west_bank_roll"):return false
  if not ["lyra","oren","ivo","recruit_sable"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id in ["lowwater_enemy_gear","lowwater_steal_baggage"] and not level.enemies.any(func(foe):return foe.name=="Dike raider" and foe.get("packed_gear","")=="tether_staff"):return false
  if id=="lowwater_steal_baggage" and game.recruit_templates.get("nell",{}).get("job","")!="Duelist":return false
  if id=="lowwater_pump_yard":
   if level.map.size()!=22 or level.map[0].length()!=34:return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="pump_yard_cache" and site.has("supply_post") and game.Winch.point(site.position)==Vector2i(19,18)):return false
 if id in ["needle_tailrace","needle_lockhouses"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Needle Weir" or level.deployment<4:return false
  var sites=level.get("site_scenes",[])
  var company=["lyra","mara","sera","recruit_sable"] if id=="needle_tailrace" else ["lyra","bram","ivo","recruit_sable"]
  if not company.all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="needle_tailrace" and not sites.any(func(site):return site.id=="tailrace_grate" and site.has("barrier")):return false
  if id=="needle_lockhouses":
   if level.map.size()!=23 or level.map[0].length()!=35:return false
   if not sites.any(func(site):return site.id=="lockhouse_book" and site.has("escort")):return false
   if not sites.any(func(site):return site.id=="assessment_receipts" and site.get("stop_reserve","")=="Assessment riders"):return false
 if id in ["bent_drovers_cut","bent_emergency_evacuation"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="The Bent Mile" or level.map.size()!=20 or level.map[0].length() not in [16,35] or level.deployment<4:return false
  var gates=level.get("exits",[])
  for gate_id in ["drovers_cut","chalk_road","wagon_road"]:
   if not gates.any(func(gate):return gate.id==gate_id):return false
  if not ["lyra","oren","ivo","recruit_sable"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
 if id=="bent_carters_yard":
  var level=game.content.chapters[setup.chapter]
  var token=game.Outcomes.token(setup.chapter-1,"lockhouse_book")
  if level.place!="The Bent Mile" or level.deployment!=6 or game.forward_approach(level,[token]).is_empty():return false
  if not CARTERS_COMPANY.all(func(unit):return game.recruit_templates.get(unit,{}).get("join",99)<=setup.chapter):return false
 if id in ["scribe_lockkeepers_landing","scribe_binders_lane"]:
  var level=game.content.chapters[setup.chapter]
  var token=game.Outcomes.token(setup.chapter-2,"tail_brake")
  if level.get("field_setting","")!="scribe_close" or level.deployment!=6 or game.forward_approach(level,[token],token).is_empty():return false
  if id=="scribe_binders_lane":
   var tow_ring=game.Outcomes.token(setup.chapter-2,"@ally_talk_lead_patch")
   if game.forward_approach(level,[tow_ring],tow_ring).is_empty():return false
  if not LOCKKEEPERS_COMPANY.all(func(unit):return game.recruit_templates.get(unit,{}).get("join",99)<=setup.chapter):return false
 if id=="pale_tow_ring":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Pale Weir" or level.deployment<TOW_RING_COMPANY.size():return false
  if not TOW_RING_COMPANY.keys().all(func(unit):return game.recruit_templates.get(unit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("ally_talks",[]).any(func(talk):return talk.id=="lead_patch" and game.Winch.point(talk.get("rendezvous",{}).get("position",[-1,-1]))==TOW_RING_COMPANY.ari):return false
 if id in BENT_CHEST_SETUPS:
  var level=game.content.chapters[setup.chapter]
  if level.place!="The Bent Mile" or level.map.size()!=20 or level.map[0].length()!=35 or level.deployment<4:return false
  if not game.Raids.sites(level).any(func(site):return site.id=="east_toll_chest"):return false
  if id=="bent_recover_chest" and not level.enemies.any(func(enemy):return enemy.name=="Toll chest porter" and not enemy.has("arrival_turn")):return false
  if id=="bent_slip_through" and not level.enemies.any(func(enemy):return enemy.name=="Southfold guard" and not enemy.has("arrival_turn")):return false
  if not ["lyra","nell","sera","bram"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
 if id=="bent_skirmisher":
  var level=game.content.chapters[setup.chapter]
  if level.place!="The Bent Mile" or level.map.size()!=20 or level.map[0].length()!=35 or level.deployment<4:return false
  if not ["lyra","bram","recruit_sable","recruit_meret"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.enemies.any(func(enemy):return enemy.name=="Wagon outrider" and enemy.job=="Rider"):return false
 if id=="archive_indoor_riders":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Drowned Archive" or not level.get("force_dismount",false) or level.deployment<4:return false
  if not ["bram","una","recruit_jory"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
 if id in ["archive_plate_vault","archive_counterproof","archive_infirmary"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Drowned Archive" or level.deployment<4:return false
  var staged=["lyra","ivo","recruit_arden","recruit_tem"] if id=="archive_plate_vault" else ["lyra","mara","nell","recruit_tem"]
  if id=="archive_infirmary":staged=["lyra","mara","nell","recruit_meret"]
  if not staged.all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="archive_plate_vault" and not level.get("promised_bridges",[]).any(func(bridge):return bridge.token==game.Outcomes.token(setup.chapter-1,"east_watch_roll")):return false
  if id!="archive_plate_vault":
   if level.map.size()!=26 or level.map[0].length()!=38:return false
   var sites=level.get("site_scenes",[])
   if not sites.any(func(site):return site.id=="stack_partition" and site.has("barrier")):return false
   if not sites.any(func(site):return site.id=="counterproof_box" and site.has("chest")):return false
   if id=="archive_infirmary" and not sites.any(func(site):return site.id=="infirmary_ledger" and site.get("stop_reserve","")=="Stack infirmarian"):return false
 if id=="archive_bindery_punt":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Drowned Archive" or level.deployment<ARCHIVE_PUNT.size():return false
  if not ARCHIVE_PUNT.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var gate=game.Outcomes.token(setup.chapter-1,"petitioners_gate")
  if not game.Ferries.sites(level).any(func(site):return site.id=="bindery_punt" and site.ferry.get("launch",{}).get("token","")==gate):return false
 if id=="archive_service_surge":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Drowned Archive" or level.deployment<ARCHIVE_INTAKE.size() or level.map.size()!=26 or level.map[0].length()!=38:return false
  if not ARCHIVE_INTAKE.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if level.get("flood",{}).get("first",0)!=4 or game.Flood.current(level)!=Vector2i.DOWN:return false
  var flooded=game.Flood.points(level.flood)
  if ARCHIVE_INTAKE.lyra not in flooded or ARCHIVE_INTAKE.recruit_sable not in flooded:return false
 if id=="archive_anwen":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Drowned Archive" or level.deployment<ARCHIVE_ANWEN.size():return false
  if not ARCHIVE_ANWEN.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var receipt=game.Outcomes.token(setup.chapter-1,"@detained_procession_reader")
  if not game.Civilians.holding_sites(level).any(func(site):return site.id=="anwen_vault" and site.get("opening_detention",{}).get("token","")==receipt):return false
  if not level.enemies.any(func(foe):return foe.get("co_commander",false) and game.Winch.point(foe.position)==Vector2i(12,17)):return false
 if id=="archive_marta":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Drowned Archive" or level.deployment<ARCHIVE_MARTA.size():return false
  if not ARCHIVE_MARTA.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var token=game.Outcomes.token(setup.chapter-5,"@detained_feeder_gauge_house")
  if not game.Civilians.holding_sites(level).any(func(site):return site.id=="marta_intake" and site.get("opening_detention",{}).get("token","")==token):return false
 if id in ["archive_shutters","archive_shutter_watch"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Drowned Archive" or level.deployment<SHUTTER_COMPANY.size():return false
  if not SHUTTER_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var shutters=level.get("site_scenes",[]).filter(func(site):return site.get("signal_light",false))
  if not ["gallery_shutter","vault_shutter"].all(func(key):return shutters.any(func(site):return site.id==key)):return false
  if id=="archive_shutter_watch":
   if not shutters.any(func(site):return site.id=="vault_shutter" and site.get(game.Fog.CONTESTABLE,false)):return false
   if not level.enemies.any(func(foe):return foe.get("name","")=="Low stair sweep" and foe.get("arrival_turn",0)==3):return false
 if id=="archive_readers_stair":
  var level=game.content.chapters[setup.chapter]
  var token=game.Outcomes.token(setup.chapter-1,"procession_reader")
  if level.place!="Drowned Archive" or level.deployment!=6 or game.forward_approach(level,[token]).is_empty():return false
  if not ["lyra","recruit_sable","recruit_arden","recruit_linnet","nell","recruit_tem"].all(func(unit):return game.recruit_templates.get(unit,{}).get("join",99)<=setup.chapter):return false
 if id=="archive_lamp_refuge":
  var level=game.content.chapters[setup.chapter]
  if level.get("field_setting","")!="print_room" or game.recruit_templates.get("recruit_sable",{}).get("join",99)>setup.chapter:return false
  if not level.get("site_scenes",[]).any(func(site):
   return site.id=="kes" and game.Civilians.point(site.position)==Vector2i(6,3) and site.get("escort",{}).has("refuge") and game.Civilians.point(site.escort.refuge.position)==Vector2i(6,4)):return false
  if level.map[3][5] in ["#","~"]:return false
 if id in ["archive_cut_bridge","archive_covered_retreat"]:
  var level=game.content.chapters[setup.chapter]
  var company=ARCHIVE_CROSSING if id=="archive_cut_bridge" else ARCHIVE_WITHDRAWAL
  if level.place!="Drowned Archive" or level.deployment<company.size():return false
  if not company.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="service_bridge" and game.Barriers.is_bridge(site) and game.Barriers.point(site)==ARCHIVE_CROSSING.recruit_tem):return false
  if id=="archive_covered_retreat":
   var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
   if not (company.values()+[Vector2i(6,17)]).all(func(tile):
    return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"] and not level.enemies.any(func(enemy):return game.Winch.point(enemy.position)==tile)):return false
 if id=="archive_two_fronts":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Drowned Archive" or level.objective!="boss" or level.deployment<ARCHIVE_FRONTS.size():return false
  if not ARCHIVE_FRONTS.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if level.enemies.size()<6 or not level.enemies[5].get("co_commander",false):return false
  if game.Winch.point(level.enemies[0].position)!=Vector2i(14,4) or game.Winch.point(level.enemies[5].position)!=Vector2i(12,17):return false
 if id=="steps_clerks_entrance":
  var level=game.content.chapters[setup.chapter]
  var token=game.Outcomes.token(setup.chapter-1,"@ally_talk_watch_signature")
  if level.place!="Charter Steps" or level.deployment!=6 or game.forward_approach(level,[token],token).is_empty():return false
  if not ["lyra","oren","sera","ivo","recruit_arden","recruit_tem"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="east_watch_roll" and site.get("stop_reserve","")=="East watch relief"):return false
 if id=="steps_local_watch":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Charter Steps" or level.deployment<4:return false
  if not level.get("local_companies",[]).any(func(aid):return aid.company=="West Ridge Lamplighters"):return false
 if id in ["steps_registry_lane","steps_procession_gate"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Charter Steps" or level.deployment<4:return false
  var staged=["lyra","oren","sera","recruit_arden"] if id=="steps_registry_lane" else ["lyra","recruit_sable","recruit_arden","recruit_linnet"]
  if not staged.all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var sites=level.get("site_scenes",[])
  if id=="steps_registry_lane" and not sites.any(func(site):return site.id=="east_watch_roll" and site.get("stop_reserve","")=="East watch relief"):return false
  if id=="steps_procession_gate":
   if level.map.size()!=24 or level.map[0].length()!=38:return false
   if not sites.any(func(site):return site.id=="procession_reader" and site.has("escort")):return false
   if not sites.any(func(site):return site.id=="procession_gate" and site.has("opens_tile")):return false
 if id=="steps_lease_receipts":
  var level=game.content.chapters[setup.chapter]
  var outcome=game.Outcomes.token(setup.chapter-1,"east_lease_roll")
  var order=game.ReserveOrders.alternate_arrival(level,"Watch relief",[outcome])
  if level.place!="Charter Steps" or order.get("turn",0)!=5 or game.Winch.point(order.position)!=Vector2i(2,7):return false
 if id in ["steps_encircle","steps_lunge"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Charter Steps" or level.deployment<STAIR_COMPANY.size():return false
  if not STAIR_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.enemies.any(func(unit):return unit.name=="Upper stair guard"):return false
 if id=="steps_find_the_seam":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Charter Steps" or level.deployment<3 or level.map.size()<=10 or level.map[10].length()<=17:return false
  if not level.enemies.any(func(unit):return unit.name=="Registry steward" and game.Winch.point(unit.position)==Vector2i(17,10)):return false
  if not ["lyra","nell","ivo"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
 if id in ["mill_south_race","mill_east_lease","mill_second_wind","mill_lamplight"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Mill Gate" or level.deployment<4:return false
  var veteran="recruit_sable" if id=="mill_south_race" else "recruit_arden"
  if not ["lyra","recruit_jory","recruit_meret",veteran].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var sites=level.get("site_scenes",[])
  if id=="mill_south_race" and not sites.any(func(site):return site.id=="wheel_shed_armory" and site.has("armory")):return false
  if id in ["mill_east_lease","mill_second_wind"]:
   if level.map.size()!=24 or level.map[0].length()!=37:return false
   if not sites.any(func(site):return site.id=="east_mill_winch" and site.has("floodgate")):return false
   if not sites.any(func(site):return site.id=="east_lease_roll" and site.get("stop_reserve")=="East tally detail"):return false
  if id=="mill_second_wind" and not level.enemies.any(func(unit):return unit.name=="Mill watch"):return false
  if id=="mill_lamplight" and not level.enemies.any(func(unit):
   return unit.name=="Mill watch" and game.Winch.point(unit.position)==Vector2i(9,7) and unit.item=="javelin"):return false
 if id in ["mill_far_guard","mill_issued_longbow"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Mill Gate" or level.deployment<FAR_GUARD_COMPANY.size():return false
  if not FAR_GUARD_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
  if not FAR_GUARD_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
  if level.enemies.any(func(enemy):return game.Winch.point(enemy.position) in FAR_GUARD_COMPANY.values()):return false
  if not level.enemies.any(func(enemy):return enemy.name=="Roof marksman" and game.Winch.point(enemy.position)==Vector2i(9,1)):return false
  if id=="mill_far_guard" and not level.enemies.any(func(enemy):return enemy.name=="Wheel house guard" and game.Winch.point(enemy.position)==Vector2i(9,3)):return false
  if id=="mill_issued_longbow" and not level.enemies.any(func(enemy):
   return enemy.name=="Roof marksman" and enemy.get("item","")=="longbow" and enemy.get("packed_gear","")==game.GearDrops.EQUIPPED):return false
 if id in ["mill_vengeance","mill_faultline"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Mill Gate" or level.deployment<MILL_VENGEANCE.size():return false
  if not MILL_VENGEANCE.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if game.recruit_templates.mara.job!="Corsair" or game.recruit_templates.ivo.job!="Warden":return false
  if not level.enemies.any(func(enemy):return enemy.name=="Mill watch" and game.Winch.point(enemy.position)==Vector2i(9,7)):return false
 if id=="mill_cavalry_charge":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Mill Gate" or level.deployment<MILL_CHARGE.size():return false
  if not MILL_CHARGE.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if game.recruit_templates.recruit_jory.job!="Rider" or not level.enemies.any(func(foe):return foe.name=="Mill watch" and game.Winch.point(foe.position)==Vector2i(9,7)):return false
 if id in ["mill_measured_guard","mill_quick_volley","mill_interpose"]:
  var level=game.content.chapters[setup.chapter]
  var company=MILL_INTERPOSE_COMPANY if id=="mill_interpose" else MILL_GUARD_COMPANY
  if level.place!="Mill Gate" or level.deployment<company.size():return false
  var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
  if not company.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not company.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
  if level.enemies.any(func(enemy):return game.Winch.point(enemy.position) in company.values()):return false
  if not level.enemies.any(func(unit):return unit.name=="Mill watch" and unit.job=="Knight" and unit.item=="javelin" and game.Winch.point(unit.position)==Vector2i(9,7)):return false
  if not level.enemies.any(func(unit):return unit.name=="Grain cart rider" and unit.item=="javelin" and game.Winch.point(unit.position)==Vector2i(13,13)):return false
 if id in ["scribe_ferry_annex","scribe_escort_hold","scribe_annex_skiff","scribe_press_yard","scribe_stretcher_plank"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Scribe’s Close" or level.deployment<4:return false
  var staged=["lyra","bram","recruit_tem","recruit_meret"] if id in ["scribe_ferry_annex","scribe_escort_hold","scribe_annex_skiff"] else ["lyra","recruit_tem","recruit_linnet","recruit_sable"]
  if id=="scribe_stretcher_plank":staged=["lyra","recruit_meret","recruit_linnet","oren"]
  if not staged.all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id in ["scribe_ferry_annex","scribe_escort_hold","scribe_annex_skiff"] and not level.get("site_scenes",[]).any(func(site):return site.id=="late_ferry_clerk" and site.has("escort")):return false
  if id=="scribe_annex_skiff" and not game.Ferries.escort_sites(level).any(func(site):
   return site.id=="annex_skiff" and game.Ferries.berths(site)==[Vector2i(16,11),Vector2i(18,11)]):return false
  if id=="scribe_escort_hold":
   if level.map.size()!=24 or level.map[0].length()!=36:return false
   if not game.Readings.stations(level).any(func(site):return site.id=="south_stile" and game.Winch.point(site.position)==Vector2i(6,9)):return false
  if id=="scribe_press_yard":
   if level.map.size()!=24 or level.map[0].length()!=36:return false
   if not game.SupplyPosts.sites(level).any(func(site):return site.id=="spare_type"):return false
  if id=="scribe_stretcher_plank" and not level.get("ally_talks",[]).any(func(talk):return talk.id=="stretcher_plank" and talk.members==["recruit_meret","recruit_linnet"] and not talk.lines.is_empty()):return false
 if id in ["beacon_charcoal_road","beacon_east_ladder","beacon_signal_relay","beacon_contested_signal"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="West Beacon" or level.deployment<4:return false
  if id!="beacon_charcoal_road" and (level.map.size()!=25 or level.map[0].length()!=37):return false
  if id=="beacon_signal_relay":
   var ids=game.Fog.relay_sites(level).map(func(site):return site.id)
   if ids.size()!=3 or not ["charcoal_lamp","ladder_lamp","widows_wick"].all(func(lamp):return lamp in ids):return false
  if id=="beacon_contested_signal" and not level.enemies.any(func(foe):return foe.name=="Torchrush crew"):return false
  var lamp_id="charcoal_lamp" if id in ["beacon_charcoal_road","beacon_contested_signal"] else "ladder_lamp"
  if not level.get("site_scenes",[]).any(func(site):return site.id==lamp_id and site.get("signal_light",false)):return false
  if id=="beacon_contested_signal":
   var lighting=level.get("opening_signals",{}).get(lamp_id,{})
   if lighting!= {"token":game.Outcomes.token(setup.chapter-1,"feeder_gauge_house"),"seen":true}:return false
  if not ["lyra","ivo","recruit_tem","recruit_sable"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
 if id=="beacon_runa":
  var level=game.content.chapters[setup.chapter]
  if level.place!="West Beacon" or level.deployment<RUNA_COMPANY.size():return false
  if not RUNA_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var bounds=Rect2i(0,0,level.map[0].length(),level.map.size())
  if not RUNA_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="runa_wickkeeper" and site.get("escort",{}).has("refuge")):return false
 if id=="beacon_windlass":
  var level=game.content.chapters[setup.chapter]
  if level.place!="West Beacon" or level.deployment<3:return false
  if not ["lyra","ivo","recruit_tem"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="north_rail_windlass" and game.Bells.is_windlass(site) and game.Bells.point(site)==Vector2i(5,4)):return false
 if id in ["beacon_long_sight","beacon_pinning_shot"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="West Beacon" or level.deployment<4 or level.map.size()!=25 or level.map[0].length()!=37:return false
  if not ["lyra","ivo","recruit_tem","recruit_sable"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.enemies.any(func(foe):return foe.name=="Ladder lookout" and foe.item=="longbow" and game.Winch.point(foe.position)==Vector2i(34,13)):return false
 if id in ["pale_settling_basin","pale_counterdeck","pale_enemy_winch","pale_tailrace_brake","pale_gauge_keeper","pale_shutter_alarm","pale_lower_patrol","pale_hold_line","pale_shield_escort","pale_infirmarian"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Pale Weir" or level.deployment<4:return false
  var company=["lyra","bram","tarin","recruit_sable"] if id=="pale_hold_line" else ["lyra","bram","sera","recruit_sable" if id in ["pale_settling_basin","pale_counterdeck","pale_enemy_winch"] else "recruit_meret"]
  if id=="pale_shield_escort":company=["lyra","bram","sera","tarin"]
  if not company.all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="pale_settling_basin" and not level.get("site_scenes",[]).any(func(site):return site.id=="settling_gate" and site.has("floodgate")):return false
  if id=="pale_lower_patrol" and not level.enemies.any(func(enemy):
   return enemy.get("name")=="Lower lock surveyor" and enemy.get("patrol_route",[]).map(game.Winch.point)==[Vector2i(11,13),Vector2i(14,13),Vector2i(13,9),Vector2i(11,10)]):return false
  if id=="pale_infirmarian" and not level.enemies.any(func(enemy):
   var talk=enemy.get("parley",{})
   return talk.get("recruit")=="recruit_linnet" and talk.get("speaker")=="recruit_meret" and game.Winch.point(enemy.position)==Vector2i(13,14)):return false
  if id=="pale_hold_line" and not level.enemies.any(func(enemy):
   return enemy.get("name")=="Winch guard" and enemy.job=="Knight" and game.Winch.point(enemy.position)==Vector2i(12,6)):return false
  if id=="pale_shield_escort" and not level.enemies.any(func(enemy):
   return enemy.get("name")=="Sluice spark" and game.Winch.point(enemy.position)==Vector2i(12,5) and enemy.get(game.Pair.ENEMY_ESCORT)=="Winch guard"):return false
  if id=="pale_enemy_winch" and not level.get("site_scenes",[]).any(func(site):
   return site.id=="settling_gate" and site.get("floodgate",{}).get(game.Winch.ENEMY_OPERATOR,"")=="Lower lock surveyor"):return false
  if id in ["pale_counterdeck","pale_enemy_winch"] and not level.get("site_scenes",[]).any(func(site):
   return site.id=="settling_gate" and site.get("floodgate",{}).has("raises") and game.Winch.point(site.floodgate.raises)==Vector2i(9,15)):return false
  if id=="pale_gauge_keeper":
   if not ["recruit_tem","recruit_sable"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="feeder_gauge_house" and site.has("escort")):return false
   if not level.get("promised_bridges",[]).any(func(bridge):return game.Winch.point(bridge.position)==Vector2i(9,10) and bridge.token==game.Outcomes.token(setup.chapter-2,game.Outcomes.DISPATCH)):return false
  if id=="pale_shutter_alarm":
   if not ["bram","recruit_sable"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
   if not level.site_scenes.any(func(site):return site.id=="middle_lock_lamp" and site.get("signal_light",false) and game.Winch.point(site.position)==Vector2i(8,4)):return false
   if level.map.size()<=9 or level.map[9].length()<=13:return false
   if not level.hard_enemies.any(func(enemy):return enemy.get("name","")=="Stone road escort" and enemy.get("arrival_site","")=="middle_lock_lamp"):return false
  if id=="pale_tailrace_brake":
   if level.map.size()!=24 or level.map[0].length()!=36:return false
   if game.Flood.stop_scene(level)!="tail_brake":return false
 if id in ["measures_south_court","measures_delivery_yard","measures_records_stair","measures_pella","measures_pella_held"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="House of Measures" or level.deployment<4:return false
  var sites=level.get("site_scenes",[])
  var company=["lyra","sera","recruit_jory","recruit_meret"] if id=="measures_south_court" else ["lyra","recruit_sable","recruit_jory","recruit_meret"]
  if not company.all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id in ["measures_pella","measures_pella_held"]:
   if level.deployment!=6 or not ["oren","sera"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
   var saved=game.Outcomes.token(setup.chapter-2,"pella")
   var route=game.ReserveOrders.alternate_arrival(level,"Late escort",[saved])
   if route.is_empty() or route.turn!=6 or game.Winch.point(route.position)!=Vector2i(2,8):return false
  if id=="measures_south_court" and not sites.any(func(site):return site.id=="erased_roster"):return false
  if id=="measures_delivery_yard":
   if level.map.size()!=23 or level.map[0].length()!=36:return false
   if not sites.any(func(site):return site.id=="yard_armory" and site.has("armory")):return false
  if id=="measures_records_stair":
   var withdrawal=level.get("commander_withdrawal",{})
   if withdrawal.is_empty() or game.Winch.point(withdrawal.exit)!=Vector2i(18,0):return false
 if id in ["lantern_outer_berths","quay_pilots_seal","quay_grain_barge","quay_grain_landing"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Lantern Quay" or level.deployment<4:return false
  var sites=level.get("site_scenes",[])
  if not ["lyra","oren","sera","recruit_meret"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="lantern_outer_berths" and not sites.any(func(site):return site.id=="outer_storm_bell" and site.has("siege")):return false
  if id in ["quay_pilots_seal","quay_grain_barge"]:
   if level.map.size()!=23 or level.map[0].length()!=36:return false
   if not ["inner_chain_order","outer_berth_order"].all(func(id_value):return sites.any(func(site):return site.id==id_value and site.has("shared_order"))):return false
  if id=="quay_grain_landing":
   if level.deployment!=6 or not ["recruit_jory","recruit_sable"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
   var token=game.Outcomes.token(setup.chapter-1,"@late_visit_kiln_deliveries")
   var approach=game.forward_approach(level,[token],token)
   if approach.is_empty() or approach.positions.map(game.Winch.point)!=[Vector2i(15,8),Vector2i(16,9)]:return false
  if id=="quay_grain_barge":
   var route=level.get("reserve_routes",{}).get("Contract swords",{})
   if route.is_empty() or game.Winch.point(route.position)!=Vector2i(21,5) or route.get("turn")!=5:return false
 if id=="quay_guard_break":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Lantern Quay" or level.deployment<4 or game.recruit_templates.get("recruit_sable",{}).get("join",99)>setup.chapter:return false
  if not level.enemies.any(func(foe):return foe.name=="Contract swords" and game.Winch.point(foe.position)==Vector2i(8,8)):return false
 if id in ["quay_ferry","quay_manifest"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Lantern Quay" or level.deployment<4:return false
  var ferries=game.Ferries.sites(level)
  if not ferries.any(func(site):return site.id=="outer_quay_ferry" and game.Ferries.berths(site)==[Vector2i(19,8),Vector2i(27,8)]):return false
  if not ["lyra","oren","recruit_jory","recruit_sable"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="quay_manifest" and (not level.get("dispatch",{}).get("optional",false) or game.Courier.pickup(level)!=Vector2i(17,8)):return false
 if id=="quay_hooded_lamp":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Lantern Quay" or level.deployment<4 or not level.has("dispatch"):return false
  if not ["lyra","recruit_sable","recruit_meret","recruit_jory"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not game.Fog.reflectors(level).any(func(site):return site.id=="quay_hooded_lamp" and game.Winch.point(site.position)==Vector2i(18,8)):return false
 if id in ["kiln_ash_yard","kiln_renewal","kiln_surgeon_pass","kiln_firing_floor","kiln_impounded_warrants","kiln_tally_pen","kiln_night_watch"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Kiln Court" or level.deployment<4:return false
  if id=="kiln_ash_yard" and (not level.enemies.any(func(enemy):return enemy.get("name","")=="Ash-bank watch") or not level.has("ridges")):return false
  if id in ["kiln_renewal","kiln_surgeon_pass"]:
   if not ["lyra","sera","recruit_meret","recruit_sable"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
   if not level.enemies.any(func(enemy):
    return enemy.name=="Granary surgeon" and enemy.job=="Warden" and game.Winch.point(enemy.position)==Vector2i(12,4)):return false
  if id=="kiln_surgeon_pass" and (not level.enemies.any(func(enemy):return enemy.get(game.Surrender.PASS_KEY)=="granary_surgeon") or level.enemies[0].get("name","")!="Quartermaster Olt"):return false
  if id=="kiln_night_watch":
   if not level.site_scenes.any(func(site):return site.id=="kiln_deliveries" and site.has("late_lines")):return false
   if not ["lyra","sera","recruit_sable","recruit_meret"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  if id in ["kiln_tally_pen","kiln_night_watch"] and not game.Civilians.holding_sites(level).any(func(site):return site.id=="pella" and game.Winch.point(site.escort.holding.position)==Vector2i(10,7)):return false
  if id=="kiln_firing_floor":
   if level.map.size()!=23 or level.map[0].length()!=36 or not game.Flood.is_steam(level):return false
   if game.Flood.stop_position(level)!=Vector2i(26,17):return false
   if not ["lyra","sera","recruit_meret","recruit_sable"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="kiln_impounded_warrants":
   if level.map.size()!=23 or level.map[0].length()!=36:return false
   if not ["lyra","sera","silas","recruit_meret"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
   if not game.Treasure.chests(level).any(func(site):
    return site.id=="impounded_warrants" and game.Winch.point(site.position)==Vector2i(30,16) and site.chest.get("delivery",{}).get("token")==game.Outcomes.token(setup.chapter-1,"@raid_east_toll_chest")):return false
 if id=="kiln_drive_back":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Kiln Court" or level.deployment<DRIVE_COMPANY.size():return false
  if not DRIVE_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.enemies.any(func(foe):return foe.name=="Kiln door guard" and game.Winch.point(foe.position)==Vector2i(6,5)):return false
 if id=="spell_exertion" and (game.content.chapters[setup.chapter].title!="An Unclaimed Crown" or game.content.chapters[setup.chapter].deployment<4 or game.recruit_templates.get("tarin",{}).get("join",99)>setup.chapter or game.recruit_templates.get("ivo",{}).get("job","")!="Warden"):return false
 if id=="wounded_bridge":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Cinderford" or level.map.size()<6 or level.map[4].substr(3,5)!="pppp=" or level.map[5][3]!="p" or level.deployment<4:return false
  if not ["lyra","oren","sera","ivo"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)==0):return false
 if id in ["cinderford_orchard","cinderford_ferry","cinderford_ropewalk","cinderford_smite","cinderford_reposition","cinderford_art_training","cinderford_mill_dispatch"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Cinderford" or level.map.size()<16 or level.map[0].length()<24 or level.deployment<4:return false
  if not ["lyra","oren","sera","ivo"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)==0):return false
  if id=="cinderford_orchard" and not level.get("site_scenes",[]).any(func(site):return site.id=="orchard_baskets" and site.has("supply_post")):return false
  if id=="cinderford_ropewalk":
   if level.map.size()!=20 or level.map[0].length()!=30:return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="pell_ropewalk" and site.get("escort",{}).has("refuge")):return false
   if not level.enemies.any(func(enemy):return enemy.get("name","")=="Ropewalk bow"):return false
  if id=="cinderford_smite":
   if level.map.size()!=20 or level.map[0].length()!=30 or level.map[15][23]!="~":return false
   if not level.enemies.any(func(enemy):return enemy.get("name","")=="Ropewalk bow"):return false
  if id in ["cinderford_reposition","cinderford_art_training"]:
   if level.map[14].substr(23,5)!="fpppp":return false
   if not level.enemies.any(func(enemy):return enemy.get("name","")=="Ropewalk bow"):return false
  if id=="cinderford_mill_dispatch":
   if not level.get("site_scenes",[]).any(func(site):return site.id=="mill_dispatch" and site.get("stop_reserve","")=="Ferry levy" and game.Winch.point(site.position)==Vector2i(10,7)):return false
   if not level.get("hard_enemies",[]).any(func(enemy):return enemy.get("name","")=="Mill bridge watch" and enemy.get("item","")=="longbow" and game.Winch.point(enemy.position)==Vector2i(10,7)):return false
  if id=="cinderford_ferry":
   if not level.get("site_scenes",[]).any(func(site):return site.id=="ferry_slate" and Vector2i(site.position[0],site.position[1])==Vector2i(20,13)):return false
   if not level.enemies.any(func(enemy):return enemy.get("name","")=="Ropewalk bow" and Vector2i(enemy.position[0],enemy.position[1])==Vector2i(18,13)):return false
   if not level.get("hard_enemies",[]).any(func(enemy):return enemy.get("name","")=="Ferry levy" and enemy.get("arrival_turn")==3):return false
 if id in ["windscar_packet","windscar_road_camp"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Windscar Pass" or level.deployment<4 or not level.has("dispatch"):return false
  if not ["silas","bram","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="windscar_road_camp":
   if not level.get("site_scenes",[]).any(func(site):return site.id=="embassy_road_camp" and site.get("refill_tonics",false)):return false
 if id=="windscar_ravine_lamp":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Windscar Pass" or level.map.size()<27 or level.deployment<4 or not level.has("dispatch"):return false
  if not ["silas","bram","vela"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="ravine_waylamp" and site.get("signal_contestable",false) and game.Winch.point(site.position)==Vector2i(11,21)):return false
 if id=="windscar_dispatch_start":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Windscar Pass" or level.deployment!=6 or not game.Courier.required(level):return false
  if not ["lyra","silas","bram","ivo","una","sera"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  if game.Courier.pickup(level)!=Vector2i(1,5) or game.Winch.point(level.dispatch.destination)!=Vector2i(20,14):return false
  var tokens=["bonded_freight","salt_pier_windbreak","@late_visit_mole_watch_signal"].map(func(event):return game.Outcomes.token(setup.chapter-1,event))
  if game.forward_approaches(level,tokens).size()!=3:return false
 if id=="windscar_pilot_stair":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Windscar Pass" or level.deployment!=FLOUR_TRACK_COMPANY.size():return false
  if not FLOUR_TRACK_COMPANY.all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  var late=game.Outcomes.token(setup.chapter-1,"@late_visit_mole_watch_signal")
  var route=game.forward_approach(level,[late])
  if route.is_empty() or route.positions.map(game.Winch.point)!=[Vector2i(9,21)]:return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="ravine_waylamp" and site.get("signal_light",false)):return false
 if id in ["windscar_flour_track","windscar_canvas"]:
  var level=game.content.chapters[setup.chapter]
  var freight=game.Outcomes.token(setup.chapter-1,"bonded_freight")
  if level.place!="Windscar Pass" or level.deployment!=FLOUR_TRACK_COMPANY.size():return false
  if not FLOUR_TRACK_COMPANY.all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  var approach=game.forward_approach(level,[freight])
  if approach.is_empty() or approach.positions.map(game.Winch.point)!=[Vector2i(5,11),Vector2i(6,11)]:return false
  if id=="windscar_canvas":
   var canvas=game.forward_approach(level,[game.Outcomes.token(setup.chapter-1,"salt_pier_windbreak")])
   if canvas.is_empty() or canvas.positions.map(game.Winch.point)!=[Vector2i(5,5),Vector2i(6,5)]:return false
 if id in ["abbey_relief","abbey_recovery"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Hallow Abbey" or level.objective!="boss" or game.Winch.point(level.objective_position)!=Vector2i(12,4):return false
  if not ["lyra","ivo","sera","esme"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  if game.content.chapters.size()<=4 or game.content.chapters[4].place!="Kingsroad" or not 4 in game.trials.section_starts:return false
  if not ["maelin","tovin"].all(func(member):return game.recruit_templates.has(member)):return false
 if id in ["hallow_granary_screen","hallow_attendance_roll","hallow_infirmary"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Hallow Abbey" or level.deployment<4 or game.recruit_templates.get("esme",{}).get("join",99)>setup.chapter:return false
  var size=Vector2i(level.map[0].length(),level.map.size())
  if size not in [Vector2i(26,19),Vector2i(34,23)]:return false
  if id=="hallow_infirmary":
   if size!=Vector2i(34,23):return false
   if not ["rook","oren"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="infirmary_patients" and site.has("escort")):return false
  if id=="hallow_granary_screen":
   if game.recruit_templates.get("mara",{}).get("join",99)>setup.chapter:return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="granary_screen" and site.has("barrier")):return false
  if id=="hallow_attendance_roll":
   if game.recruit_templates.get("rook",{}).get("join",99)>setup.chapter:return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="gallery_wicket" and site.has("opens_tile")):return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="attendance_roll"):return false
 if id=="outer_harbor_coffer":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Glass Harbor" or level.deployment<4 or game.recruit_templates.get("nell",{}).get("join",99)>setup.chapter:return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="outer_pier_coffer" and site.has("chest")):return false
 if id in ["harbor_quay_lamps","harbor_receipt_lamp"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Glass Harbor" or level.deployment<4 or Vector2i(level.map[0].length(),level.map.size()) not in [Vector2i(29,19),Vector2i(36,23)]:return false
  if not ["dax","sera","ivo"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="market_quay_lamp" and site.get("signal_light",false)):return false
  if id=="harbor_receipt_lamp":
   if game.recruit_templates.get("cassian",{}).get("join",99)>setup.chapter:return false
   if level.get("opening_signals",{}).get("market_quay_lamp",{}).get("token")!=game.Outcomes.token(setup.chapter-1,"toll_register"):return false
 if id in ["harbor_sling_bridge","dock_casting_axe"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Glass Harbor" or level.deployment<4 or Vector2i(level.map[0].length(),level.map.size()) not in [Vector2i(29,19),Vector2i(36,23)]:return false
  if not ["nell","dax","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("promised_bridges",[]).any(func(bridge):return bridge.token==game.Outcomes.token(setup.chapter-1,"freight_orders")):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="bonded_freight" and site.get("refill_tonics",false)):return false
 if id=="harbor_breakwater":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Glass Harbor" or level.map.size()!=23 or level.map[0].length()!=36 or level.deployment<4:return false
  if not ["dax","nell","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not game.Ferries.sites(level).any(func(site):return site.id=="breakwater_ferry"):return false
 if id=="harbor_crosswinds":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Glass Harbor" or level.deployment<4 or game.Crosswinds.stop_scene(level)!="salt_pier_windbreak":return false
  if game.recruit_templates.get("vela",{}).get("join",99)>setup.chapter:return false
 if id in ["greywood_wheel","greywood_charcoal_guard","greywood_kiln_lamp","greywood_plank_lamp"]:
  var level=game.authored_chapters[setup.chapter]
  if level.place!="Greywood" or level.deployment<4:return false
  var size=Vector2i(level.map[0].length(),level.map.size())
  if id=="greywood_charcoal_guard":
   if size!=Vector2i(30,22) or not game.Fog.supports_fog(level):return false
   if game.recruit_templates.get("tarin",{}).get("join",99)>setup.chapter:return false
   if not level.get("hard_enemies",[]).any(func(enemy):return enemy.get("name","")=="Charcoal guard" and game.Winch.point(enemy.position)==Vector2i(2,10)):return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="eda_wheel" and site.has("escort") and game.Civilians.point(site.escort.shelter)==Vector2i(2,10)):return false
  elif id=="greywood_wheel":
   if size not in [Vector2i(20,16),Vector2i(30,22)]:return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="eda_wheel" and site.has("escort")):return false
  elif size!=Vector2i(30,22) or not level.get("site_scenes",[]).any(func(site):return site.id=="kiln_lamp" and site.get("signal_light",false)):return false
  if id=="greywood_plank_lamp" and not level.get("opening_signals",{}).has(id):return false
 if creek_study and not has_greywood_rain(game):return false
 if id in ["reed_south_approach","reed_flour_wagons","reed_two_wagon_roads","reed_millrace_orders","reed_toll_lamp","reed_toll_relief","reed_command_range"]:
  var level=game.authored_chapters[setup.chapter]
  if level.place!="Reed Crossing" or level.deployment<4 or game.recruit_templates.get("tarin",{}).get("join",99)>setup.chapter:return false
  var size=Vector2i(level.map[0].length(),level.map.size())
  if size not in [Vector2i(25,18),Vector2i(32,22)]:return false
  if id=="reed_south_approach" and not level.get("site_scenes",[]).any(func(site):return site.id=="lower_towpath_deck" and site.has("floodgate")):return false
  if id=="reed_two_wagon_roads":
   var bounds=Rect2i(0,0,size.x,size.y)
   if not WAGON_COMPANY.keys().all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
   if not WAGON_COMPANY.values().all(func(tile):return bounds.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
   if level.enemies.any(func(enemy):return game.Winch.point(enemy.position) in WAGON_COMPANY.values()):return false
   if not level.get("site_scenes",[]).any(func(site):
    return site.id=="flour_wagons" and game.Winch.point(site.get("escort",{}).get("refuge",{}).get("position",[-1,-1]))==Vector2i(23,10)):return false
  if id=="reed_millrace_orders":
   if not ["mara","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
   if size!=Vector2i(32,22) or not level.site_scenes.any(func(site):return site.id=="millrace_orders" and site.get("stop_reserve","")=="Lock-road collector"):return false
   if not level.site_scenes.any(func(site):return site.id=="millrace_deck" and site.has("floodgate")):return false
  if id in ["reed_toll_lamp","reed_toll_relief"]:
   if size!=Vector2i(32,22) or not game.Fog.supports_fog(level):return false
   if not level.site_scenes.any(func(site):return site.id=="reed_toll_lamp" and site.get("signal_light",false)):return false
   if not ["oren","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
   if id=="reed_toll_relief":
    if game.recruit_templates.get("ivo",{}).get("job","")!="Warden":return false
    if not level.hard_enemies.any(func(enemy):return enemy.get("name","")=="Tollhouse relief" and enemy.get("arrival_site","")=="reed_toll_lamp" and enemy.get("arrival_on_schedule",false) and enemy.get("arrival_turn")==5):return false
  if id=="reed_command_range":
   if size!=Vector2i(32,22) or game.Winch.point(level.enemies[0].position)!=Vector2i(12,4):return false
   if not level.enemies.any(func(unit):return unit.job=="Vanguard" and game.Winch.point(unit.position)==Vector2i(11,6)):return false
   if not ["oren","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if id=="reed_flour_wagons":
   if game.recruit_templates.get("mara",{}).get("join",99)>setup.chapter:return false
   if not level.get("site_scenes",[]).any(func(site):return site.id=="flour_wagons" and site.has("escort")):return false
   if not level.get("promised_bridges",[]).any(func(bridge):return bridge.token==game.Outcomes.token(0,"ferry_slate")):return false
   if not level.enemies.any(func(enemy):return enemy.get("name","")=="East stair watch" and enemy.get("arrival_turn")==5):return false
 if id=="kingsroad_approaches":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Kingsroad" or level.deployment!=6:return false
  if not ["lyra","ivo","faye","cassian","sera","bram"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  var paths=game.authored_approaches(level)
  var tokens=paths.map(func(path):return path.token)
  if not [game.Outcomes.token(setup.chapter-1,"granary_screen"),game.Outcomes.token(setup.chapter-1,"@refuge_infirmary_patients")].all(func(token):return token in tokens):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="towpath_lamp" and site.get("signal_light",false)):return false
 if id=="kingsroad_quay":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Kingsroad" or level.deployment<4 or not ["bram","faye","ivo"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="toll_register" and Vector2i(site.position[0],site.position[1])==Vector2i(12,9) and site.get("stop_reserve","")=="Crown relief rider"):return false
 if id=="kingsroad_freight":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Kingsroad" or Vector2i(level.map[0].length(),level.map.size()) not in [Vector2i(28,19),Vector2i(34,22)] or level.deployment<4:return false
  if not ["bram","sera","ivo"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="freight_orders" and Vector2i(site.position[0],site.position[1])==Vector2i(24,12) and site.get("stop_reserve","")=="East toll escort"):return false
 if id=="kingsroad_wagon_barn":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Kingsroad" or level.map.size()!=22 or level.map[0].length()!=34 or level.deployment<4:return false
  if not ["cassian","bram","sera"].all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not level.get("site_scenes",[]).any(func(site):return site.id=="wagon_barn" and game.Winch.point(site.position)==Vector2i(30,16)):return false
 if id in ["exposing_strikes","heavy_weapon_recovery"] and (game.content.chapters[setup.chapter].title!="An Unclaimed Crown" or game.content.chapters[setup.chapter].deployment<4 or game.recruit_templates.get("ivo",{}).get("job","")!="Warden"):return false
 if id=="disarming_blow" and (game.content.chapters[setup.chapter].title!="Salt and Embers" or game.content.chapters[setup.chapter].deployment<4 or game.recruit_templates.get("ivo",{}).get("job","")!="Warden"):return false
 if id in ["rescue_load","field_stabilize"] and (game.content.chapters[setup.chapter].title!="Stone Remembers" or game.content.chapters[setup.chapter].deployment<4 or game.recruit_templates.get("bram",{}).get("join",99)>setup.chapter):return false
 if id=="tether_staff" and (game.content.chapters[setup.chapter].title!="Three Witnesses" or game.recruit_templates.get("ivo",{}).get("job","")!="Warden" or game.recruit_templates.get("recruit_tem",{}).get("join",99)>setup.chapter):return false
 if id=="commons_staff" and (game.content.chapters[setup.chapter].title!="The Unlocked Mill" or game.recruit_templates.get("ivo",{}).get("job","")!="Warden"):return false
 if id=="mill_gather":
  var level=game.content.chapters[setup.chapter]
  if level.title!="The Unlocked Mill" or level.deployment<MILL_GATHER.size():return false
  if not MILL_GATHER.keys().all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
 if id=="latch_staff" and (game.content.chapters[setup.chapter].title!="Room for Every Banner" or game.recruit_templates.get("ivo",{}).get("job","")!="Warden"):return false
 if id=="rivet_staff" and (game.content.chapters[setup.chapter].title!="Beneath the Flood Line" or game.recruit_templates.get("ivo",{}).get("job","")!="Warden"):return false
 if id=="briar_staff":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Scribe’s Close" or level.deployment<BRIAR_COMPANY.size() or not game.Briar.supports(level):return false
  if not BRIAR_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not game.Briar.bare_plot(level,Vector2i(10,6)):return false
  if not level.enemies.any(func(enemy):return enemy.name=="East road raider" and game.Winch.point(enemy.position)==Vector2i(11,6)):return false
 if id=="recall_patient":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Crown Approach" or level.deployment<THREE_STAVES_COMPANY.size():return false
  if not THREE_STAVES_COMPANY.keys().all(func(recruit):return game.recruit_templates.get(recruit,{}).get("join",99)<=setup.chapter):return false
  if not ["ivo","esme","galen"].all(func(recruit):return game.recruit_templates[recruit].job=="Warden"):return false
  var required_tiles=THREE_STAVES_COMPANY.values()+[Vector2i(2,4),Vector2i(2,5)]
  var board=Rect2i(0,0,level.map[0].length(),level.map.size())
  if not required_tiles.all(func(tile):return board.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
  if level.enemies.any(func(enemy):return game.Winch.point(enemy.position) in required_tiles):return false
 if id=="lantern_staff" and (game.content.chapters[setup.chapter].title!="Three Fires in the Dark" or game.content.chapters[setup.chapter].get("field_setting")!="night_beacon" or game.recruit_templates.get("ivo",{}).get("job","")!="Warden"):return false
 if id in ["charter_lanterns","charter_transfers","charter_mirror"]:
  var level=game.content.chapters[setup.chapter]
  if level.place!="Drowned Archive" or not game.Fog.supports_fog(level) or level.deployment<4:return false
  var wardens=["recruit_meret","recruit_linnet"]
  if not wardens.all(func(person):return game.recruit_templates.get(person,{}).get("job","")=="Warden" and game.recruit_templates[person].join<=setup.chapter):return false
  if id=="charter_transfers" and game.recruit_templates.get("recruit_sable",{}).get("join",99)>setup.chapter:return false
  if id=="charter_mirror" and not level.enemies.any(func(unit):return unit.name=="Low stair sweep"):return false
 if id=="mirror_staff":
  var level=game.content.chapters[setup.chapter]
  if level.title!="Three Fires in the Dark" or level.deployment<4 or level.map.size()<6 or level.map[3].length()<16:return false
  if game.recruit_templates.get("ivo",{}).get("job","")!="Warden" or not level.enemies.any(func(unit):return unit.name=="Torchrush crew"):return false
 if id=="beacon_scouting_ridge":
  var level=game.content.chapters[setup.chapter]
  if level.get("field_setting","")!="night_beacon" or level.deployment<4:return false
  if game.recruit_templates.get("recruit_tem",{}).get("job","")!="Ranger":return false
  if not level.get("ridges",[]).any(func(point):return game.Winch.point(point)==Vector2i(8,3)):return false
 if id=="discord_staff" and (game.content.chapters[setup.chapter].title!="Beneath the Flood Line" or game.recruit_templates.get("ivo",{}).get("job","")!="Warden"):return false
 if id in ["charter_binding","bane_of_the_archive","last_ward"]:
  var level=game.content.chapters[setup.chapter]
  if level.title!="Beneath the Flood Line" or level.deployment<4 or level.map.size()<5 or level.map[4].length()<11:return false
  if not ["Upper gallery reader","Gallery bow"].all(func(name):return level.enemies.any(func(foe):return foe.name==name)):return false
  if not ["recruit_meret","recruit_linnet"].all(func(recruit):
   var template=game.recruit_templates.get(recruit,{})
   return template.get("job","")=="Warden" and template.get("join",99)<=setup.chapter):return false
 if id in ["charter_triage","charter_recovery","charter_wards","herald_ward"]:
  var company=CHARTER_WARDS if id in ["charter_wards","herald_ward"] else CHARTER_TRIAGE if id=="charter_triage" else CHARTER_RECOVERY
  var level=game.content.chapters[setup.chapter]
  if level.title!="Three Witnesses" or level.deployment<company.size():return false
  var board=Rect2i(0,0,level.map[0].length(),level.map.size())
  if not company.values().all(func(tile):return board.has_point(tile) and level.map[tile.y][tile.x] not in ["#","~"]):return false
  if not company.keys().all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  if level.enemies.any(func(foe):return game.Winch.point(foe.position) in company.values()):return false
  if id=="herald_ward":
   var herald_tile=Vector2i(19,10)
   if not board.has_point(herald_tile) or level.map[herald_tile.y][herald_tile.x] in ["#","~"]:return false
   if not level.enemies.any(func(foe):return foe.name=="Dame Vey’s Herald"):return false
   if level.enemies.any(func(foe):return game.Winch.point(foe.position)==herald_tile):return false
 if id=="gate_notebook" and (game.recruit_templates.get("rook",{}).get("family_elder")!="oren" or game.content.chapters.size()<=setup.chapter):return false
 if id=="training_seals" and (game.content.chapters.size()<=setup.chapter or game.training_seals_issued(setup.chapter)!=2):return false
 if id=="promotion_weapons" and (game.recruit_templates.get("lyra",{}).get("job")!="Vanguard" or game.recruit_templates.get("sera",{}).get("job")!="Ranger" or game.recruit_templates.sera.join!=0):return false
 if id=="growth_study" and (game.content.chapters[0].deployment<4 or not ["lyra","oren","sera","ivo"].all(func(unit):return game.recruit_templates.has(unit) and game.recruit_templates[unit].join==0)):return false
 if id=="stand_fast" and (game.recruit_templates.get("rook",{}).get("job")!="Knight" or game.content.chapters[3].get("environment")!="abbey"):return false
 if id=="bent_tonic_theft":
  var level=game.content.chapters[setup.chapter]
  if level.get("field_setting","")!="bent_mile" or level.deployment<3:return false
  if not level.enemies.any(func(foe):return foe.name=="Southfold guard" and foe.get("tonic_thief",false) and game.Winch.point(foe.position)==Vector2i(8,14)):return false
  if not ["lyra","oren","nell"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
 if id=="first_draw":
  var level=game.content.chapters[setup.chapter]
  if level.get("field_setting","")!="bent_mile" or level.deployment<3:return false
  if not level.enemies.any(func(foe):return foe.name=="Southfold guard" and foe.job=="Duelist" and game.Winch.point(foe.position)==Vector2i(8,14)):return false
 if id=="field_rallies" and (game.content.chapters[0].title!="Ash on the Water" or game.content.chapters[0].deployment<4 or not ["lyra","oren","sera","ivo"].all(func(unit):return game.recruit_templates.has(unit) and game.recruit_templates[unit].join==0)):return false
 if id=="forecast_rain":
  var level=game.content.chapters[setup.chapter]
  var bram=game.recruit_templates.get("bram",{})
  if level.get("field_setting")!="bent_mile" or not level.has("rain") or bram.is_empty() or bram.join>setup.chapter:return false
 if id=="windscar_snow":
  var level=game.content.chapters[setup.chapter]
  if level.place!="Windscar Pass" or not level.has("snow") or level.deployment<4:return false
  if not ["lyra","bram","sera","ivo"].all(func(member):return game.recruit_templates.get(member,{}).get("join",99)<=setup.chapter):return false
  if level.map.size()<9 or level.map[0].length()<12:return false
  if not level.enemies.any(func(unit):return game.Winch.point(unit.position)==Vector2i(6,3) and unit.job=="Rider"):return false
  if not level.enemies.any(func(unit):return game.Winch.point(unit.position)==Vector2i(9,2) and unit.job=="Arcanist"):return false
 if id=="leader_standard" and (game.content.chapters[1].get("environment")!="river" or game.content.chapters[1].get("objective")!="seize"):return false
 var armories=[]
 if id=="quay_armory":
  armories=game.Armory.sites(game.content.chapters[setup.chapter]).filter(func(site):return site.id=="quay_armory")
  if armories.is_empty() or game.content.chapters[setup.chapter].deployment<2 or game.recruit_templates.get("sera",{}).get("join",-1)!=0:return false
 game.new_campaign(setup.permadeath);game.rng.seed=seed_value
 game.action_saves=setup.action_saves;game.death_door=setup.death_door
 for flag in setup.flags:game.trials.flags[flag]=true
 if id=="section_retreat":
  game.chapter=game.trials.section_start(setup.chapter)
  for chapter in range(setup.chapter):game.story_seen.append("opening_"+str(chapter))
  game.trials.arrive(game);game.trials.capture_section(game)
 game.chapter=setup.chapter
 if setup.get("release_rules",false):
  var settings=preload("res://scripts/campaign_settings.gd").release_preset(setup.permadeath,true)
  for flag in settings:
   if flag in game.trials.flags:game.trials.flags[flag]=settings[flag]
  game.trials.release_rules=true
 if id in ["measures_pella","measures_pella_held"]:
  game.deployed=["lyra","oren","recruit_jory","recruit_sable","sera","recruit_meret"]
  for member in game.available():
   if member.id in game.deployed and member.level<15:game.award_xp(member,100*(15-int(member.level))-int(member.xp))
  var kiln=setup.chapter-2
  game.story_seen.append(game.Civilians.taken(kiln,"pella"))
  if id=="measures_pella":
   game.story_seen.append(game.Civilians.freed(kiln,"pella"))
   game.story_seen.append(game.Outcomes.token(kiln,"pella"))
  game.story_seen.append("opening_"+str(game.chapter))
  return game.set_formation_order(game.deployed)
 if id in ["kiln_night_watch","quay_grain_landing"]:
  game.deployed=["lyra","recruit_sable","sera","recruit_meret"] if id=="kiln_night_watch" else ["lyra","oren","recruit_jory","recruit_sable","sera","recruit_meret"]
  for member in game.available():
   if member.id in game.deployed and member.level<14:game.award_xp(member,100*(14-int(member.level))-int(member.xp))
  if id=="quay_grain_landing":
   game.story_seen.append(game.Outcomes.token(setup.chapter-1,"@late_visit_kiln_deliveries"))
   game.story_seen.append("opening_"+str(game.chapter))
   return game.set_formation_order(game.deployed)
 if id=="kingsroad_approaches":
  game.deployed=["lyra","ivo","faye","cassian","sera","bram"]
  game.set_formation_order(game.deployed)
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"granary_screen"))
  game.story_seen.append(game.Civilians.guided(setup.chapter-1,"infirmary_patients"))
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"@refuge_infirmary_patients"))
  game.story_seen.append("opening_"+str(game.chapter))
  return true
 if id=="second_colors":
  game.story_seen.append("opening_"+str(game.chapter))
  return true
 if id in ["training_seals","promotion_weapons"]:
  var recruits=["lyra","sera"] if id=="promotion_weapons" else ["lyra","oren","sera","ivo"]
  for member in game.available():
   if member.id in recruits and member.level<10:
    game.award_xp(member,(10-int(member.level))*100-int(member.xp))
  game.story_seen.append("opening_"+str(game.chapter))
  return true
 if id in ["camp_experience","camp_drills"]:
  game.camp_experience=150
  for member in game.available():
   if member.id in ["rook","sera"]:member.xp=70
  game.story_seen.append("opening_"+str(game.chapter))
  return true
 if id=="rest_draughts":
  var tired=game.available().filter(func(member):return member.id in ["oren","ivo"])
  if tired.size()!=2:return false
  for member in tired:member.fatigue=game.Fatigue.limit(member)
  game.ensure_leader()
  game.story_seen.append("opening_"+str(game.chapter))
  return true
 if id=="camp_sparring":
  game.run_id=game.Growth.identity_for_seed(seed_value)
  game.story_seen.append("opening_"+str(game.chapter))
  return true
 if id=="gate_notebook":
  var rook=game.roster.filter(func(unit):return unit.id=="rook")[0]
  var oren=game.Families.elder(game,rook)
  oren.weapon_exp=12;oren.assigned_skills=["steady_hand"]
  game.deployed=["lyra","rook","oren","ivo"];game.story_seen.append("opening_"+str(game.chapter))
  return true
 if id=="archive_readers_stair":
  game.deployed=["lyra","recruit_sable","recruit_arden","recruit_linnet","nell","recruit_tem"]
  game.story_seen.append(game.Outcomes.token(game.chapter-1,"procession_reader"))
  return game.set_formation_order(game.deployed)
 if id==FOLIO_SEAM.id:
  game.deployed.assign(COVER_COMPANY.keys())
  game.story_seen.append(game.Outcomes.token(FOLIO_ENDPAPER.chapter,"endpaper_inscription"))
  return game.set_formation_order(game.deployed)
 if id=="starfall_accounts":
  game.deployed=["lyra","oren","sera","ivo","noor","galen"]
  for event in ["inspection_mark","basin_ledger"]:game.story_seen.append(game.Outcomes.token(game.chapter-1,event))
  game.story_seen.append("opening_"+str(game.chapter))
  return game.set_formation_order(game.deployed)
 if id=="aqueduct_guide_stair":
  game.deployed=["lyra","bram","ivo","oren","sera","petra"]
  for event in ["ravine_recall","embassy_road_camp"]:game.story_seen.append(game.Outcomes.token(game.chapter-1,event))
  game.story_seen.append("opening_"+str(game.chapter))
  return game.set_formation_order(game.deployed)
 if id=="windscar_dispatch_start":
  game.deployed=["lyra","silas","bram","ivo","una","sera"]
  for event in ["bonded_freight","salt_pier_windbreak","@late_visit_mole_watch_signal"]:
   game.story_seen.append(game.Outcomes.token(game.chapter-1,event))
  game.story_seen.append("opening_"+str(game.chapter))
  return game.set_formation_order(game.deployed)
 if id=="windscar_pilot_stair":
  game.deployed.assign(FLOUR_TRACK_COMPANY)
  game.story_seen.append(game.Outcomes.token(game.chapter-1,"@late_visit_mole_watch_signal"))
  game.story_seen.append("opening_"+str(game.chapter))
  return game.set_formation_order(game.deployed)
 if id in ["windscar_flour_track","windscar_canvas"]:
  game.deployed.assign(FLOUR_TRACK_COMPANY)
  game.story_seen.append(game.Outcomes.token(game.chapter-1,"bonded_freight"))
  if id=="windscar_canvas":game.story_seen.append(game.Outcomes.token(game.chapter-1,"salt_pier_windbreak"))
  return game.set_formation_order(game.deployed)
 if id=="harbor_receipt_lamp":
  game.deployed=["lyra","dax","cassian","sera","ivo"].slice(0,int(game.info().deployment))
  game.story_seen.append(game.Outcomes.token(game.chapter-1,"toll_register"))
  return true
 if id=="bent_carters_yard":
  game.deployed.assign(CARTERS_COMPANY)
  game.story_seen.append(game.Outcomes.token(game.chapter-1,"lockhouse_book"))
  for member in game.available():
   if member.id in CARTERS_COMPANY and member.level<12:
    game.award_xp(member,100*(12-int(member.level))-int(member.xp))
  return game.set_formation_order(game.deployed)
 if id in ["scribe_lockkeepers_landing","scribe_binders_lane"]:
  game.deployed.assign(LOCKKEEPERS_COMPANY)
  game.story_seen.append(game.Outcomes.token(game.chapter-2,"tail_brake"))
  if id=="scribe_binders_lane":game.story_seen.append(game.Outcomes.token(game.chapter-2,"@ally_talk_lead_patch"))
  for member in game.available():
   if member.id in LOCKKEEPERS_COMPANY and member.level<17:
    game.award_xp(member,100*(17-int(member.level))-int(member.xp))
  return game.set_formation_order(game.deployed)
 if id=="steps_clerks_entrance":
  game.deployed.assign(["lyra","oren","sera","ivo","recruit_arden","recruit_tem"])
  game.story_seen.append(game.Outcomes.token(game.chapter-1,"@ally_talk_watch_signature"))
  return game.set_formation_order(game.deployed)
 if id in ["crown_west_road","crown_coal_cart"]:
  game.deployed.assign(GARDEN_COMPANY)
  var crew="vent_crew" if id=="crown_west_road" else "@refuge_vent_crew"
  if id=="crown_coal_cart":game.story_seen.append(game.Civilians.guided(9,"vent_crew"))
  for event in ["ash_yard_chalk","ash_yard_pay","quench_workers",crew]:game.story_seen.append(game.Outcomes.token(9,event))
  game.story_seen.append("opening_"+str(game.chapter))
  return game.set_formation_order(game.deployed)
 if id=="reddeep_wage_ledger":
  game.deployed.assign(GARDEN_COMPANY)
  game.story_seen.append(game.Outcomes.token(game.chapter-1,"ash_yard_chalk"))
  game.story_seen.append(game.Outcomes.token(game.chapter-1,"ash_yard_pay"))
  for member in game.available():
   if member.id in GARDEN_COMPANY and member.level<11:game.award_xp(member,100*(11-int(member.level))-int(member.xp))
  return game.set_formation_order(game.deployed)
 if id=="steps_lease_receipts":
  game.story_seen.append(game.Outcomes.token(game.chapter-1,"east_lease_roll"))
  return true
 if id=="first_lesson":
  var bond=game.supports.progress("lyra_oren").duplicate()
  bond.points=1;bond.rank=1;game.supports.state["lyra_oren"]=bond
 if id=="stand_fast":
  game.deployed=["lyra","rook","ivo"]
  var rook=game.roster.filter(func(unit):return unit.id=="rook")[0]
  game.Skills.toggle(game,rook,"stand_fast")
 if id=="bent_tonic_theft":game.deployed=["lyra","oren","nell"]
 if id=="first_draw":game.deployed=["lyra","sera","nell"]
 if id=="press_room":game.deployed=["lyra","mara","tarin","oren","ivo","sera"]
 if id=="field_rallies":game.deployed=["lyra","oren","sera","ivo"]
 if id in ["forecast_rain","windscar_snow"]:game.deployed=["lyra","bram","sera","ivo"]
 if id=="bridge_companies":
  var commands={"lyra":"runners","oren":"wardens","ivo":"cooks"}
  for member in game.roster:
   if commands.has(member.id):game.Battalions.assign(game,member,commands[member.id])
 if id in ["three_staves","recall_patient"]:
  game.deployed.assign(THREE_STAVES_COMPANY.keys())
  var staves={"ivo":"waymark_staff","esme":"solace_staff","galen":"horizon_staff"}
  for member in game.roster:
   if staves.has(member.id):game.equip(member,staves[member.id])
 if id=="vesper":
  game.deployed=["lyra","ivo"]
  for member in game.roster:
   if member.id=="ivo":game.equip(member,"vesper_staff")
 if id=="commons_staff":
  game.deployed=["lyra","oren","sera","ivo"]
  for member in game.roster:
   if member.id=="ivo" and game.equip(member,game.GroupStaff.ITEM):member.weapon_uses={game.GroupStaff.ITEM:2}
 if id=="mill_gather":
  game.deployed.assign(MILL_GATHER.keys())
  for member in game.roster:
   if member.id not in ["recruit_meret","recruit_linnet"]:continue
   if not game.equip(member,game.GroupStaff.ITEM):return false
   member.weapon_uses={game.GroupStaff.ITEM:2}
 if id=="latch_staff":
  game.deployed=["lyra","oren","sera","ivo"]
  for member in game.roster:
   if member.id=="ivo" and game.equip(member,game.StaffArts.LATCH_ITEM):member.weapon_uses={game.StaffArts.LATCH_ITEM:1}
 if id=="rivet_staff":
  game.deployed=["lyra","oren","sera","ivo"]
  var issues={
   "ivo":{"item":game.StaffArts.RIVET_ITEM,"wear":1,"ready":true},
   "lyra":{"item":"tempered_sword","wear":1,"ready":true},
   "sera":{"item":"longbow","wear":0,"ready":false},
  }
  for member in game.roster:
   if member.id not in issues:continue
   var order=issues[member.id]
   if not game.Supply.withdraw(game,member,-1,{"id":order.item}):return false
   if order.ready and not game.equip(member,order.item):return false
   member.weapon_uses={order.item:order.wear}
 if id=="beacon_scouting_ridge":game.deployed=["lyra","oren","ivo","recruit_tem"]
 if setup in FOLIO_SETUPS or id in [FOLIO_RUNNER.id,FOLIO_ESCORT.id,FOLIO_FADE.id,FOLIO_RETURN.id,FOLIO_FOLD_PASSAGE.id,FOLIO_FORK.id,FOLIO_TIDE.id,FOLIO_SEAL.id,FOLIO_ENDPAPER.id,FOLIO_CROOKED.id,FOLIO_DOOR.id,FOLIO_ENGRAVER.id,FOLIO_BINDING_LIGHT.id,FOLIO_BLUE_INK.id]:game.deployed.assign(FOLIO_COMPANY.keys())
 if id in [FOLIO_COVER.id,FOLIO_PAIRED_DOOR.id,FOLIO_PROOF.id,FOLIO_RUBBING.id]:game.deployed.assign(COVER_COMPANY.keys())
 if id in ["needle_catwalk_fog","needle_nightfall"]:game.deployed.assign(NEEDLE_SCOUTS.keys())
 if id=="lantern_staff":
  game.deployed=["lyra","oren","sera","ivo"]
  for member in game.roster:
   if member.id=="ivo" and not game.equip(member,game.StaffArts.LANTERN_ITEM):return false
 if id=="charter_lanterns":
  game.deployed=["lyra","oren","recruit_meret","recruit_linnet"]
  for member in game.roster:
   if member.id in ["recruit_meret","recruit_linnet"] and not game.equip(member,game.StaffArts.LANTERN_ITEM):return false
 if id=="briar_staff":
  game.deployed=BRIAR_COMPANY.keys()
  for member in game.available():
   if member.id in BRIAR_COMPANY and member.level<10:game.award_xp(member,100*(10-int(member.level))-int(member.xp))
   if member.id in ["recruit_meret","recruit_linnet"] and not game.equip(member,game.StaffArts.BRIAR_ITEM):return false
 if id=="charter_transfers":
  game.deployed=CHARTER_TRANSFERS.keys()
  var staves={"recruit_meret":"horizon_staff","recruit_linnet":"waymark_staff"}
  for member in game.roster:
   if staves.has(member.id) and not game.equip(member,staves[member.id]):return false
 if id in ["mirror_staff","charter_mirror"]:
  var casters=["ivo"] if id=="mirror_staff" else ["recruit_meret","recruit_linnet"]
  game.deployed=["lyra","oren","sera","ivo"] if id=="mirror_staff" else ["lyra","oren","recruit_meret","recruit_linnet"]
  for member in game.roster:
   if member.id in casters and not game.equip(member,game.StaffArts.MIRROR_ITEM):return false
 if id=="discord_staff":
  game.deployed=["lyra","oren","sera","ivo"]
  for member in game.roster:
   if member.id in game.deployed and member.level<14:game.award_xp(member,100*(14-int(member.level))-int(member.xp))
   if member.id=="ivo" and not game.equip(member,"discord_staff"):return false
 if id in ["charter_binding","bane_of_the_archive"]:
  var staves={"recruit_meret":"vigil_staff","recruit_linnet":"discord_staff"}
  if id=="bane_of_the_archive":staves={"recruit_meret":"wane_staff","recruit_linnet":"mend_staff"}
  game.deployed=["lyra","recruit_arden","recruit_meret","recruit_linnet"]
  for member in game.roster:
   if staves.has(member.id) and not game.equip(member,staves[member.id]):return false
 if id=="last_ward":game.deployed=["lyra","recruit_arden","recruit_meret","recruit_linnet"]
 if id=="charter_triage":game.deployed.assign(CHARTER_TRIAGE.keys())
 if id=="charter_recovery":
  game.deployed.assign(CHARTER_RECOVERY.keys())
  for member in game.roster:
   if member.id=="esme" and not game.equip(member,"beacon_staff"):return false
 if id in ["charter_wards","herald_ward"]:
  game.deployed.assign(CHARTER_WARDS.keys())
  for member in game.roster:
   if member.id in ["recruit_meret","recruit_linnet"] and not game.equip(member,"solace_staff"):return false
 if id=="tether_staff":
  game.deployed=["lyra","oren","ivo","recruit_tem"]
  for member in game.roster:
   if member.id=="ivo" and not game.equip(member,game.StaffArts.TETHER_ITEM):return false
 if id in ["cinderford_orchard","cinderford_ferry","cinderford_ropewalk","cinderford_smite","cinderford_reposition","cinderford_art_training","cinderford_mill_dispatch"]:game.deployed=["lyra","oren","sera","ivo"]
 if id=="wounded_bridge":game.deployed=["lyra","oren","sera","ivo"]
 if id in ["aqueduct_cistern","aqueduct_tailrace","aqueduct_overflow"]:game.deployed=["lyra","petra","bram","sera"]
 if id=="aqueduct_tailrace":game.story_seen.append(game.Outcomes.token(setup.chapter-1,"embassy_road_camp"))
 if id in ["starfall_bell","starfall_east_grille","starfall_dispatch"]:game.deployed=["lyra","noor","galen","sera"]
 if id=="starfall_apprentice_stair":
  game.deployed=["lyra","oren","sera","ivo","noor","galen"]
  if not game.set_formation_order(game.deployed):return false
 if id=="starfall_east_grille":game.story_seen.append(game.Outcomes.token(setup.chapter-1,"inspection_mark"))
 if id in ["reddeep_quench","reddeep_vent_crew","reddeep_steam","reddeep_washhouse","reddeep_armory"]:game.deployed=["lyra","bram","hale","sera"]
 if id=="reddeep_post_road":
  game.deployed=["lyra","bram","sera","ivo","hale","yuna"]
  for event in ["@ally_talk_apprentice_stair","dispatch_register","mirror_log"]:game.story_seen.append(game.Outcomes.token(game.chapter-1,event))
  game.story_seen.append("opening_"+str(game.chapter))
  return game.set_formation_order(game.deployed)
 if id=="reddeep_buried_cache":game.deployed=["lyra","nell","hale","sera"]
 if id=="reddeep_vent_crew":
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"mirror_log"))
  for member in game.roster:
   if member.id=="sera" and not game.equip(member,"longbow"):return false
 if id in ["crown_service_moat","crown_reflector"]:
  game.deployed=["lyra","sera","elian","rhea"]
  game.story_seen.append(game.Outcomes.token(9,"quench_workers"))
 if id=="crown_ash_stair":
  game.deployed=["lyra","sera","oren","ivo","elian","rhea"]
  if int(game.info().deployment)!=game.deployed.size() or not game.set_formation_order(game.deployed):return false
  for member in game.roster:
   if member.id!="lyra":continue
   if member.level<12:game.award_xp(member,100*(12-int(member.level))-int(member.xp))
   if not game.equip(member,"estoc"):return false
 if id=="crown_night_larder":
  game.deployed=["lyra","sera","elian","rhea"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"vent_crew"))
  for member in game.roster:
   if member.id!="lyra":continue
   if member.level<12:game.award_xp(member,100*(12-int(member.level))-int(member.xp))
   if not game.equip(member,"tempered_sword"):return false
 if id=="sun_two_stairs":
  game.deployed=["lyra","ivo","oren","sera","rhea","noor"]
  for event in ["night_larder","@ally_talk_ash_stair","@exchange_commander_rhea","@safe_conduct_larder_guard"]:game.story_seen.append(game.Outcomes.token(10,event))
  game.story_seen.append(game.Outcomes.token(9,"furnace_anchor"))
  game.story_seen.append("opening_"+str(game.chapter))
  return game.set_formation_order(game.deployed)
 if id in ["sun_ring_drainage","sun_service_steam","sun_engine_anchors"]:game.deployed=["lyra","rhea","oren","noor"]
 if id=="sun_service_steam":game.story_seen.append(game.Outcomes.token(10,"night_larder"))
 if id=="valley_abbey_horn":
  game.deployed=VALLEY_COMPANY.keys()
  for member in game.roster:
   if member.id in game.deployed and member.level<11:game.award_xp(member,100*(11-int(member.level))-int(member.xp))
   if member.id=="sera" and not game.equip(member,"longbow"):return false
 if id in ["lowwater_levee","lowwater_pump_yard","lowwater_enemy_gear"]:game.deployed=["lyra","oren","ivo","recruit_sable"]
 if id=="lowwater_steal_baggage":game.deployed=["lyra","oren","ivo","nell"]
 if id=="lowwater_allied_reserve":game.deployed=["lyra","oren","ivo","sera"]
 if id=="lowwater_pump_yard":game.story_seen.append(game.Outcomes.token(setup.chapter-1,"workshop_roll"))
 if id=="needle_tailrace":game.deployed=["lyra","mara","sera","recruit_sable"]
 if id=="needle_lockhouses":
  game.deployed=["lyra","bram","ivo","recruit_sable"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"pump_yard_cache"))
 if id in ["council_terraces","council_north_saddle","council_two_approaches"]:
  game.deployed=COUNCIL_COMPANY.keys()
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"counterproof_box" if id=="council_terraces" else "kes"))
  if id=="council_two_approaches":
   for approach in game.info().additional_approaches:
    if approach.name=="Pilots’ landing":game.story_seen.append(approach.token);break
  for member in game.roster:
   if member.id in game.deployed and member.level<21:game.award_xp(member,100*(21-int(member.level))-int(member.xp))
 if id in ["council_pilots_ferry","council_stolen_towpath"]:
  game.deployed.assign(COUNCIL_FERRY_COMPANY.keys())
  var ferry=game.Ferries.sites(game.info()).filter(func(site):return site.id=="pilots_ferry")[0]
  game.story_seen.append(ferry.ferry.launch.token)
  if id=="council_stolen_towpath":game.story_seen.append(game.Outcomes.token(setup.chapter-1,"@raid_counterproof_box"))
 if id in ["council_abbey_medicine","council_infirmary_order"]:
  game.deployed.assign(COUNCIL_MEDICINE_COMPANY.keys())
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"kes"))
  if id=="council_infirmary_order":game.story_seen.append(game.Outcomes.token(setup.chapter-1,"infirmary_ledger"))
 if id in ["council_countermarch","council_ceasefire"]:
  game.deployed=COUNTERMARCH_COMPANY.keys()
  if id=="council_ceasefire":game.story_seen.append(game.info().commander_truce.token)
  for member in game.roster:
   if member.id in game.deployed and member.level<21:game.award_xp(member,100*(21-int(member.level))-int(member.xp))
 if id in ["bent_drovers_cut","bent_emergency_evacuation"]:game.deployed=["lyra","oren","ivo","recruit_sable"]
 if id in BENT_CHEST_SETUPS:
  game.deployed=["lyra","nell","sera","bram"]
  if id!="bent_slip_through":game.story_seen.append(game.Outcomes.token(setup.chapter-1,"assessment_receipts"))
  if id in ["bent_retry_raids","bent_slip_through"]:game.trials.pressure=1
  for member in game.roster:
   if member.id=="sera" and not game.equip(member,"longbow"):return false
   if id=="bent_recover_chest" and member.id=="nell" and not game.equip(member,"dueling_sword"):return false
 if id=="bent_skirmisher":
  game.deployed=["lyra","bram","recruit_sable","recruit_meret"]
  for member in game.roster:
   if member.id=="recruit_meret" and not game.equip(member,"vigil_staff"):return false
 if id=="archive_plate_vault":
  game.deployed=["lyra","ivo","recruit_arden","recruit_tem"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"east_watch_roll"))
 if id=="archive_indoor_riders":
  game.deployed=["lyra","bram","una","recruit_jory"]
 if id=="archive_bindery_punt":
  game.deployed.assign(ARCHIVE_PUNT.keys())
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"petitioners_gate"))
 if id=="archive_service_surge":game.deployed.assign(ARCHIVE_INTAKE.keys())
 if id=="archive_anwen":
  game.deployed.assign(ARCHIVE_ANWEN.keys())
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"@detained_procession_reader"))
 if id=="archive_marta":
  game.deployed.assign(ARCHIVE_MARTA.keys())
  game.story_seen.append(game.Outcomes.token(setup.chapter-5,"@detained_feeder_gauge_house"))
 if id=="archive_counterproof":
  game.deployed=["lyra","mara","nell","recruit_tem"]
  game.story_seen.append(game.site_scene_token({"id":"type_case"}))
  for member in game.roster:
   if member.id=="mara" and not game.equip(member,"casting_axe"):return false
 if id=="archive_infirmary":
  game.deployed=["lyra","mara","nell","recruit_meret"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"procession_reader"))
  game.story_seen.append(game.site_scene_token({"id":"type_case"}))
  for member in game.roster:
   if member.id=="recruit_meret" and not game.equip(member,"mend_staff"):return false
 if id in ["archive_shutters","archive_shutter_watch"]:game.deployed=SHUTTER_COMPANY.keys()
 if id=="archive_two_fronts":game.deployed=ARCHIVE_FRONTS.keys()
 if id=="archive_cut_bridge":game.deployed=ARCHIVE_CROSSING.keys()
 if id=="archive_lamp_refuge":game.deployed.assign(["lyra","recruit_sable","recruit_meret","recruit_linnet","recruit_arden","recruit_tem"])
 if id=="archive_covered_retreat":
  game.deployed=ARCHIVE_WITHDRAWAL.keys()
  for member in game.roster:
   if member.id=="mara" and not game.equip(member,"casting_axe"):return false
 if id=="steps_local_watch":
  game.deployed=["lyra","oren","sera","ivo"]
  var company=game.info().local_companies.filter(func(aid):return aid.company=="West Ridge Lamplighters")[0]
  game.story_seen.append(company.token)
 if id=="steps_registry_lane":game.deployed=["lyra","oren","sera","recruit_arden"]
 if id=="steps_encircle":
  game.deployed=STAIR_COMPANY.keys()
  if not game.equip(game.roster[0],"tempered_sword"):return false
 if id=="steps_lunge":game.deployed=LUNGE_COMPANY.keys()
 if id=="steps_find_the_seam":
  game.deployed=["lyra","nell","ivo"]
  var nell=game.roster.filter(func(unit):return unit.id=="nell")[0]
  if nell.level<10:game.award_xp(nell,(10-int(nell.level))*100-int(nell.xp))
  if not game.equip(nell,"dueling_sword"):return false
 if id=="steps_procession_gate":
  game.deployed=["lyra","recruit_sable","recruit_arden","recruit_linnet"]
  for member in game.roster:
   if member.id=="recruit_linnet" and game.equip(member,game.StaffArts.LATCH_ITEM):member.weapon_uses={game.StaffArts.LATCH_ITEM:1}
 if id=="mill_south_race":game.deployed=["lyra","recruit_jory","recruit_meret","recruit_sable"]
 if id in ["mill_east_lease","mill_second_wind"]:game.deployed=["lyra","recruit_jory","recruit_meret","recruit_arden"]
 if id=="mill_lamplight":
  game.deployed=["lyra","recruit_jory","recruit_meret","recruit_arden"]
  var arden=game.roster.filter(func(unit):return unit.id=="recruit_arden")[0]
  if not game.equip(arden,"lamplight_blade"):return false
 if id in ["mill_measured_guard","mill_quick_volley","mill_interpose"]:
  game.deployed.assign(MILL_INTERPOSE_COMPANY.keys() if id=="mill_interpose" else MILL_GUARD_COMPANY.keys())
  var tem=game.roster.filter(func(unit):return unit.id=="recruit_tem")[0]
  if not game.equip(tem,"recurve"):return false
 if id=="mill_second_wind":
  var jory=game.roster.filter(func(unit):return unit.id=="recruit_jory")[0]
  if jory.level<20:game.award_xp(jory,(20-int(jory.level))*100-int(jory.xp))
  if not game.promote(jory,"outrider") or not game.equip(jory,"light_lance"):return false
 if id in ["mill_far_guard","mill_issued_longbow"]:
  game.deployed.assign(FAR_GUARD_COMPANY.keys())
  var sable=game.roster.filter(func(unit):return unit.id=="recruit_sable")[0]
  var level=game.promotion_options(sable).filter(func(path):return path.id=="bastion")[0].min_level
  if sable.level<level:game.award_xp(sable,(int(level)-int(sable.level))*100-int(sable.xp))
  if id=="mill_issued_longbow" and not game.Supply.owns(game,sable,"javelin"):
   if not game.Supply.withdraw(game,sable,-1,{"id":"javelin"}):return false
  if not game.promote(sable,"bastion") or not game.equip(sable,"javelin"):return false
 if id in ["mill_vengeance","mill_faultline"]:
  game.deployed.assign(MILL_VENGEANCE.keys())
  var mara=game.roster.filter(func(unit):return unit.id=="mara")[0]
  if mara.level<12:game.award_xp(mara,(12-int(mara.level))*100-int(mara.xp))
  var ivo=game.roster.filter(func(unit):return unit.id=="ivo")[0]
  if not game.equip(ivo,"solace_staff" if id=="mill_faultline" else "mend_staff"):return false
  if id=="mill_faultline" and not game.equip(mara,"faultline_axe"):return false
 if id=="mill_cavalry_charge":
  game.deployed.assign(MILL_CHARGE.keys())
  var jory=game.roster.filter(func(unit):return unit.id=="recruit_jory")[0]
  if not game.equip(jory,"iron_lance"):return false
 if id in ["scribe_ferry_annex","scribe_escort_hold","scribe_annex_skiff"]:game.deployed=["lyra","bram","recruit_tem","recruit_meret"]
 if id=="scribe_press_yard":game.deployed=["lyra","recruit_tem","recruit_linnet","recruit_sable"]
 if id=="scribe_stretcher_plank":game.deployed=["lyra","recruit_meret","recruit_linnet","oren"]
 if id in ["beacon_charcoal_road","beacon_east_ladder","beacon_signal_relay","beacon_contested_signal"]:game.deployed=["lyra","ivo","recruit_tem","recruit_sable"]
 if id=="beacon_runa":game.deployed.assign(RUNA_COMPANY.keys())
 if id=="beacon_windlass":game.deployed=["lyra","ivo","recruit_tem"]
 if id in ["beacon_long_sight","beacon_pinning_shot"]:
  game.deployed=["lyra","ivo","recruit_tem","recruit_sable"]
  var ranger=game.roster.filter(func(unit):return unit.id=="recruit_tem")[0]
  if id=="beacon_long_sight":
   if ranger.level<12:game.award_xp(ranger,(12-int(ranger.level))*100-int(ranger.xp))
   if not game.promote(ranger,"sharpshooter"):return false
  if not game.equip(ranger,"longbow"):return false
 if id=="beacon_contested_signal":game.story_seen.append(game.Outcomes.token(setup.chapter-1,"feeder_gauge_house"))
 if id in ["pale_settling_basin","pale_counterdeck","pale_enemy_winch"]:game.deployed=["lyra","bram","sera","recruit_sable"]
 if id=="pale_tow_ring":game.deployed.assign(TOW_RING_COMPANY.keys())
 if id=="pale_gauge_keeper":
  game.deployed=["lyra","recruit_meret","recruit_tem","recruit_sable"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-2,game.Outcomes.DISPATCH))
 if id=="pale_shutter_alarm":game.deployed=["lyra","bram","recruit_meret","recruit_sable"]
 if id=="pale_hold_line":game.deployed=["lyra","bram","tarin","recruit_sable"]
 if id=="pale_shield_escort":game.deployed=["lyra","bram","sera","tarin"]
 if id in ["pale_tailrace_brake","pale_lower_patrol","pale_infirmarian"]:
  game.deployed=["lyra","bram","sera","recruit_meret"]
  if id=="pale_tailrace_brake":game.story_seen.append(game.Outcomes.token(18,"yard_armory"))
 if id=="measures_south_court":game.deployed=["lyra","recruit_jory","sera","recruit_meret"]
 if id=="measures_records_stair":game.deployed=["lyra","recruit_sable","recruit_jory","sera"]
 if id=="measures_delivery_yard":
  game.deployed=["lyra","recruit_sable","recruit_jory","recruit_meret"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"outer_berth_order"))
 if id in ["lantern_outer_berths","quay_pilots_seal","quay_grain_barge"]:game.deployed=["lyra","oren","sera","recruit_meret"]
 if id=="quay_pilots_seal":game.story_seen.append(game.Outcomes.token(setup.chapter-1,"wash_valve"))
 if id=="quay_grain_barge":game.story_seen.append(game.Outcomes.token(setup.chapter-1,"kiln_deliveries"))
 if id=="quay_hooded_lamp":
  game.deployed=["lyra","recruit_sable","recruit_meret","recruit_jory"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"kiln_deliveries"))
 if id in ["quay_ferry","quay_manifest","quay_guard_break"]:game.deployed=["lyra","oren","recruit_jory","recruit_sable"]
 if id=="kiln_ash_yard":
  game.deployed=["lyra","mara","sera","ivo"]
  for member in game.roster:
   if member.id=="sera" and not game.equip(member,"longbow"):return false
 if id in ["kiln_tally_pen","kiln_renewal","kiln_surgeon_pass"]:game.deployed=["lyra","recruit_sable","sera","recruit_meret"]
 if id=="kiln_renewal":
  var sera=game.roster.filter(func(unit):return unit.id=="sera")[0]
  if sera.level<12:game.award_xp(sera,(12-int(sera.level))*100-int(sera.xp))
  if not game.promote(sera,"sharpshooter") or not game.equip(sera,"longbow"):return false
 if id=="kiln_drive_back":
  game.deployed.assign(DRIVE_COMPANY.keys())
  var sable=game.roster.filter(func(unit):return unit.id=="recruit_sable")[0]
  if not game.equip(sable,"kiln_pike"):return false
 if id=="kiln_firing_floor":
  game.deployed=["lyra","sera","recruit_meret","recruit_sable"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"east_toll_chest"))
 if id=="kiln_impounded_warrants":
  game.deployed=["lyra","sera","silas","recruit_meret"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"@raid_east_toll_chest"))
 if id in ["windscar_packet","windscar_road_camp"]:game.deployed=["lyra","silas","bram","sera"]
 if id=="windscar_road_camp":game.story_seen.append(game.Outcomes.token(5,"bonded_freight"))
 if id=="windscar_ravine_lamp":game.deployed=["lyra","silas","bram","vela"]
 if id=="hallow_granary_screen":game.deployed=["lyra","mara","sera","esme"]
 if id=="hallow_attendance_roll":game.deployed=["lyra","esme","sera","rook"]
 if id=="hallow_infirmary":game.deployed=["lyra","esme","rook","oren"]
 if id=="outer_harbor_coffer":game.deployed=["lyra","nell","sera","ivo"]
 if id=="harbor_quay_lamps":game.deployed=["lyra","dax","sera","ivo"]
 if id=="harbor_breakwater":game.deployed=["lyra","dax","nell","sera"]
 if id in ["harbor_sling_bridge","dock_casting_axe"]:
  game.deployed=["lyra","nell","sera","dax"]
  game.story_seen.append(game.Outcomes.token(setup.chapter-1,"freight_orders"))
  if id=="dock_casting_axe":
   for member in game.roster:
    if member.id=="dax" and not game.equip(member,"casting_axe"):return false
 if creek_study or id in ["greywood_wheel","greywood_kiln_lamp","greywood_plank_lamp"]:game.deployed=["lyra","oren","sera","ivo"]
 if id=="greywood_charcoal_guard":game.deployed=["lyra","oren","tarin","ivo"]
 if id=="greywood_plank_lamp":
  game.story_seen.append(game.authored_chapters[setup.chapter].opening_signals[id].token)
 if creek_study or id=="greywood_kiln_lamp":
  for member in game.roster:
   if member.id=="sera":
    member.item="longbow"
    game.normalize_equipment(member)
 if id=="reed_south_approach":game.deployed=["lyra","oren","ivo","tarin"]
 if id in ["reed_flour_wagons","reed_two_wagon_roads"]:
  game.deployed=["lyra","mara","sera","tarin"]
  game.story_seen.append(game.Outcomes.token(0,"ferry_slate"))
 if id=="reed_millrace_orders":game.deployed=["lyra","mara","sera","tarin"]
 if id in ["reed_toll_lamp","reed_command_range"]:game.deployed=["lyra","oren","sera","tarin"]
 if id=="reed_toll_relief":
  game.deployed=["lyra","oren","sera","ivo"]
  # The release chronicle issues this staff at Reed Crossing. Stock Debug
  # fixtures use the full catalog, where the ordinary unlock is much later.
  for member in game.roster:
   if member.id=="ivo":
    member.item=game.StaffArts.LANTERN_ITEM
    game.normalize_equipment(member)
 if id=="kingsroad_quay":game.deployed=["lyra","bram","faye","ivo"]
 if id=="kingsroad_freight":
  game.deployed=["lyra","bram","sera","ivo"]
  for member in game.roster:
   if member.id=="sera" and not game.equip(member,"longbow"):return false
 if id=="kingsroad_wagon_barn":
  game.deployed=["lyra","cassian","sera","bram"]
  for member in game.roster:
   if member.id=="sera" and not game.equip(member,"longbow"):return false
 if id=="spell_exertion":
  game.deployed=["lyra","oren","ivo","tarin"]
  for member in game.roster:
   if member.id=="tarin" and not game.equip(member,"thunder"):return false
 if id in ["bitterreed","exposing_strikes","disarming_blow","heavy_weapon_recovery"]:
  game.deployed=["lyra","oren","sera","ivo"]
  for member in game.roster:
   if member.id=="sera" and id=="bitterreed":game.equip(member,"bitterreed_bow")
   elif member.id=="lyra" and id=="exposing_strikes":game.equip(member,"dueling_sword")
   elif member.id=="lyra" and id=="heavy_weapon_recovery":
    if not game.equip(member,"tempered_sword"):return false
   elif member.id=="lyra" and id=="disarming_blow":
    if not game.equip(member,"hookguard_sword"):return false
   elif member.id=="ivo":game.equip(member,"mend_staff")
 if id in ["salt_wings","pier_canto","harbor_crosswinds"]:
  game.deployed=["lyra","bram","ivo"]
  if id=="harbor_crosswinds":game.deployed.append("vela")
  for member in game.roster:
   if member.id=="bram":
    game.equip(member,"javelin")
    if id!="pier_canto":game.Flight.toggle(game,member)
 if id=="ford_relay":game.deployed=["lyra","oren","sera","nell"]
 if id=="last_edge":
  var leader=game.roster[0]
  game.equip(leader,"dueling_sword");leader.weapon_uses={"dueling_sword":1}
 if id in ["abbey_relief","abbey_recovery"]:
  game.deployed=["lyra","ivo","sera","esme"]
  game.Supply.add(game,game.roster[0],{"id":"dueling_sword"})
  if not game.equip(game.roster[0],"dueling_sword"):return false
  game.award_xp(game.roster[0],500)
 if id=="legacy_recruits":game.deployed=["lyra","sera","ivo","esme"]
 if id=="growth_study":
  game.deployed=["lyra","oren","sera","ivo"]
  game.run_id=game.Growth.identity_for_seed(seed_value)
 if id in ["rescue_load","field_stabilize","aqueduct_sluice"]:
  game.deployed=["lyra","petra" if id=="aqueduct_sluice" else "oren","bram","ivo"]
  for member in game.roster:
   if member.id in game.deployed and member.level<10:game.award_xp(member,100*(10-int(member.level))-int(member.xp))
 if id=="aqueduct_retry":
  game.deployed=["lyra","oren","sera","ivo","tarin","ari"]
  game.trials.pressure=1
 game.story_seen.append("opening_"+str(game.chapter));game.start_battle()
 if id=="quay_armory":
  var sera=game.living("player").filter(func(unit):return unit.id=="sera")[0]
  var tile=game.Armory.point(armories[0]);sera.x=tile.x;sera.y=tile.y
 elif id=="commons_staff":
  var positions={"lyra":Vector2i(2,6),"oren":Vector2i(1,5),"sera":Vector2i(2,9),"ivo":Vector2i(2,5)}
  for member in game.living("player"):
   var point=positions[member.id];member.x=point.x;member.y=point.y
   if member.id!="ivo":member.hp=member.max_hp-(3 if member.id=="oren" else 8)
 elif id=="mill_gather":
  for member in game.living("player"):
   var point=MILL_GATHER[member.id];member.x=point.x;member.y=point.y
   if member.id in ["lyra","oren"]:member.hp=member.max_hp-9
  game.rewind.begin_phase(game)
 elif id=="latch_staff":
  for member in game.living("player"):
   if member.id=="ivo":member.x=6;member.y=6
   elif member.id=="lyra":member.x=7;member.y=7;member.hp=member.max_hp-6
 elif id=="rivet_staff":
  var placements={"lyra":Vector2i(6,3),"ivo":Vector2i(6,4),"sera":Vector2i(5,4),"oren":Vector2i(5,3)}
  for member in game.living("player"):
   var point=placements[member.id];member.x=point.x;member.y=point.y
   if member.id=="lyra":member.hp=member.max_hp-8
 elif id=="briar_staff":
  for member in game.living("player"):
   var tile=BRIAR_COMPANY[member.id]
   if game.terrain_profile(tile).move<=0:return false
   if game.living("enemy").any(func(enemy):return game.pos(enemy)==tile):return false
   game.FieldAssists.place(game,member,tile)
  game.rewind.begin_phase(game)
 elif id==FOLIO_RUNNER.id:
  for unit in game.standing_company():
   if unit.id=="ivo":unit.x=6;unit.y=12
  game.rewind.begin_phase(game)
 elif id==FOLIO_REWRITE.id:
  var oren=game.standing_company().filter(func(unit):return unit.id=="oren")[0]
  oren.x=7;oren.y=10
  game.story_seen.append(game.site_scene_token({"id":"blotted_line"}))
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="folio_upper_ink":
  for unit in game.units:
   var tile=FOLIO_COMPANY.get(unit.id,game.pos(unit))
   if unit.team=="enemy" and unit.name=="Red ink keeper":tile=Vector2i(12,9)
   unit.x=tile.x;unit.y=tile.y
 elif id=="folio_blot_road":
  var positions={"lyra":Vector2i(18,8),"oren":Vector2i(17,8),"sera":Vector2i(13,8),"ivo":Vector2i(16,8),"Red ink keeper":Vector2i(12,9)}
  for unit in game.units:
   var tile=positions.get(unit.id,positions.get(unit.name,game.pos(unit)))
   unit.x=tile.x;unit.y=tile.y
  game.story_seen.append(game.site_scene_token({"id":"upper_ink"}))
  game.rewind.begin_phase(game)
 elif id==FOLIO_ERASER.id:
  var positions={"oren":Vector2i(13,8),"sera":Vector2i(11,8),"lyra":Vector2i(13,7),"ivo":Vector2i(12,10),"Red ink keeper":Vector2i(7,9)}
  for unit in game.units:
   var tile=positions.get(unit.id,positions.get(unit.name,game.pos(unit)))
   unit.x=tile.x;unit.y=tile.y
  game.story_seen.append(game.site_scene_token({"id":"upper_ink"}))
  game.begin_enemy_phase()
  game.next_player_turn()
 elif id=="folio_wall_sight":
  var positions={"sera":Vector2i(10,13),"lyra":Vector2i(7,12),"oren":Vector2i(7,13),"ivo":Vector2i(7,14),"Page cutter":Vector2i(12,13)}
  for unit in game.units:
   var tile=positions.get(unit.id,positions.get(unit.name,game.pos(unit)))
   unit.x=tile.x;unit.y=tile.y
 elif id in [FOLIO_CROOKED.id,FOLIO_DOOR.id]:
  var positions=CROOKED_PLACEMENT if id==FOLIO_CROOKED.id else DOOR_PLACEMENT
  for unit in game.units:
   var tile=positions.get(unit.id,positions.get(unit.name,game.pos(unit)))
   unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id in [FOLIO_ENGRAVER.id,FOLIO_BINDING_LIGHT.id]:
  var positions=ENGRAVER_PLACEMENT if id==FOLIO_ENGRAVER.id else BINDING_PLACEMENT
  for unit in game.living("player"):
   var tile=positions[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id==FOLIO_BLUE_INK.id:
  for unit in game.living("player"):
   var tile=INK_PLACEMENT[unit.id];unit.x=tile.x;unit.y=tile.y
  game.story_seen.append(game.site_scene_token({"id":"upper_ink"}))
  game.turn=4
  game.rewind.begin_phase(game)
 elif id==FOLIO_ESCORT.id:
  var positions={"lyra":Vector2i(23,18),"oren":Vector2i(24,17),"sera":Vector2i(22,17),"ivo":Vector2i(23,16)}
  for unit in game.living("player"):
   var tile=positions[unit.id];unit.x=tile.x;unit.y=tile.y
  game.story_seen.append(game.site_scene_token({"id":"lower_well"}))
  game.turn=6
  game.rewind.begin_phase(game)
 elif id==FOLIO_FADE.id:
  var positions={"lyra":Vector2i(23,11),"oren":Vector2i(24,10),"sera":Vector2i(23,9),"ivo":Vector2i(23,10)}
  for unit in game.living("player"):
   var tile=positions[unit.id];unit.x=tile.x;unit.y=tile.y
  game.story_seen.append(game.site_scene_token({"id":"upper_well"}))
  game.rewind.begin_phase(game)
 elif id==FOLIO_RETURN.id:
  for unit in game.units:
   var tile=RETURN_WELL_COMPANY.get(unit.id,Vector2i(22,9) if unit.name=="Seam scribe" else game.pos(unit))
   unit.x=tile.x;unit.y=tile.y
  var road=game.info().site_scenes.filter(func(site):return site.id=="seam_nib")[0]
  game.story_seen.append(game.site_scene_token(road))
  game.Winch.close_ink_road(game,road)
  game.turn=3
  game.rewind.begin_phase(game)
 elif id==FOLIO_FOLD_PASSAGE.id:
  for unit in game.living("player"):
   var tile=FOLD_PASSAGE_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  game.story_seen.append(game.site_scene_token({"id":"upper_well"}))
  game.rewind.begin_phase(game)
 elif id==FOLIO_FORK.id:
  for unit in game.living("player"):
   var tile=FOLIO_FORK_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  for site in ["upper_well","fork_entry_ink"]:game.story_seen.append(game.site_scene_token({"id":site}))
  game.rewind.begin_phase(game)
 elif id==FOLIO_TIDE.id:
  for unit in game.living("player"):
   var tile=TIDE_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  game.story_seen.append(game.site_scene_token({"id":"upper_well"}))
  game.turn=int(game.info().flood.first)
  game.rewind.begin_phase(game)
 elif id==FOLIO_SEAL.id:
  for unit in game.living("player"):
   var tile=SEAL_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):
   enemy.ai="guard"
   if enemy.name=="Black nib guard":
    enemy.x=11;enemy.y=10;enemy.move=1;enemy.ai="pursue"
  game.Fog.record_scouting(game)
 elif id==FOLIO_ENDPAPER.id:
  for unit in game.living("player"):
   var tile=ENDPAPER_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  game.story_seen.append(game.site_scene_token({"id":"lower_well"}))
  game.turn=9
  game.bring_in_enemy_waves()
  game.rewind.begin_phase(game)
 elif id==FOLIO_COVER.id:
  for unit in game.living("player"):
   var tile=COVER_COMPANY[unit.id]
   unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id==FOLIO_PROOF.id:
  for road in PROOF_ROADS:game.story_seen.append(game.site_scene_token({"id":road}))
  for member in game.living("player"):game.FieldAssists.place(game,member,PROOF_COMPANY[member.id])
  var compositor=game.at(PROOF_COMPOSITOR)
  compositor.hp=mini(5,game.Surrender.limit(compositor))
  game.at(PROOF_BINDER).hp=1
  game.scouted_ground.clear();game.scouting_reports.clear()
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id in [FOLIO_PAIRED_DOOR.id,FOLIO_RUBBING.id]:
  game.story_seen.append(game.site_scene_token({"id":"cover_south_well"}))
  var placements=RUBBING_COMPANY if id==FOLIO_RUBBING.id else PAIRED_DOOR_COMPANY
  for unit in game.living("player"):
   var tile=placements[unit.id]
   unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):
   if enemy.name=="Compositor":enemy.x=22;enemy.y=9
  game.scouted_ground.clear();game.scouting_reports.clear()
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id in ["needle_catwalk_fog","needle_nightfall"]:
  for unit in game.living("player"):
   var tile=NEEDLE_SCOUTS[unit.id];unit.x=tile.x;unit.y=tile.y
  if id=="needle_nightfall":game.turn=int(game.info().nightfall_turn)-1
  game.rewind.begin_phase(game)
 elif id=="beacon_scouting_ridge":
  var placements={"lyra":Vector2i(5,4),"oren":Vector2i(4,4),"ivo":Vector2i(6,4),"recruit_tem":Vector2i(7,3)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif id=="lantern_staff":
  var placements={"lyra":Vector2i(4,5),"ivo":Vector2i(4,4),"sera":Vector2i(2,5),"oren":Vector2i(3,4)}
  for member in game.living("player"):
   var point=placements[member.id];member.x=point.x;member.y=point.y
   if member.id=="lyra":member.hp=member.max_hp-7
 elif id=="charter_lanterns":
  var placements={"lyra":Vector2i(5,2),"oren":Vector2i(5,3),"recruit_meret":Vector2i(6,4),"recruit_linnet":Vector2i(6,5)}
  for member in game.living("player"):
   var point=placements[member.id];member.x=point.x;member.y=point.y
  game.rewind.begin_phase(game)
 elif id=="charter_transfers":
  for member in game.living("player"):
   var point: Vector2i=CHARTER_TRANSFERS[member.id];member.x=point.x;member.y=point.y
  game.rewind.begin_phase(game)
 elif id=="charter_mirror":
  var tiles={"lyra":Vector2i(7,4),"oren":Vector2i(6,3),"recruit_meret":Vector2i(6,4),"recruit_linnet":Vector2i(5,4)}
  for member in game.living("player"):game.FieldAssists.place(game,member,tiles[member.id])
  var lyra=game.at(tiles.lyra);lyra.hp=lyra.max_hp-7
  game.turn=4;game.bring_in_enemy_waves()
  var sweep=game.living("enemy").filter(func(unit):return unit.name=="Low stair sweep")
  if sweep.size()!=1:return false
  game.FieldAssists.place(game,sweep[0],Vector2i(10,4))
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="mirror_staff":
  var positions={"lyra":Vector2i(7,5),"ivo":Vector2i(7,4),"sera":Vector2i(6,4),"oren":Vector2i(6,5),
   "Beacon guard":Vector2i(15,3),"Torchrush crew":Vector2i(10,5)}
  for unit in game.units:
   var point=positions.get(unit.id,positions.get(unit.name,game.pos(unit)))
   unit.x=point.x;unit.y=point.y
   if unit.id=="lyra":unit.hp=unit.max_hp-7
  game.rewind.begin_phase(game)
 elif id=="discord_staff":
  var placements={"lyra":Vector2i(5,3),"ivo":Vector2i(6,4),"sera":Vector2i(6,3),"oren":Vector2i(5,4),
   "Upper gallery reader":Vector2i(8,4),"Gallery bow":Vector2i(9,4)}
  for unit in game.units:
   var point=placements.get(unit.id,placements.get(unit.name,game.pos(unit)))
   unit.x=point.x;unit.y=point.y
 elif id=="charter_binding":
  var placements={"lyra":Vector2i(5,3),"recruit_arden":Vector2i(5,4),"recruit_meret":Vector2i(6,4),"recruit_linnet":Vector2i(9,4),"Upper gallery reader":Vector2i(8,4)}
  for unit in game.units:
   var point=placements.get(unit.id,placements.get(unit.name,game.pos(unit)))
   unit.x=point.x;unit.y=point.y
   if unit.id=="lyra":unit.hp=unit.max_hp-8
  game.rewind.begin_phase(game)
 elif id=="bane_of_the_archive":
  var placements={"lyra":Vector2i(5,3),"recruit_arden":Vector2i(5,4),"recruit_meret":Vector2i(6,4),"recruit_linnet":Vector2i(6,3),"Upper gallery reader":Vector2i(8,4)}
  for unit in game.units:
   var point=placements.get(unit.id,placements.get(unit.name,game.pos(unit)))
   unit.x=point.x;unit.y=point.y
   if unit.id=="lyra":game.Conditions.apply(unit,game.Conditions.WITHER)
  game.rewind.begin_phase(game)
 elif id=="last_ward":
  var placements={"lyra":Vector2i(4,3),"recruit_arden":Vector2i(5,3),"recruit_meret":Vector2i(6,4),"recruit_linnet":Vector2i(5,4),"Gallery bow":Vector2i(9,4)}
  var meret=game.living("player").filter(func(unit):return unit.id=="recruit_meret")[0]
  meret.hp=4
  for unit in game.units:
   var point=placements.get(unit.id,placements.get(unit.name,game.pos(unit)))
   unit.x=point.x;unit.y=point.y
   if unit.team=="enemy":unit.ai="guard"
   if unit.name=="Gallery bow":unit.speed=meret.speed+3
  game.rewind.begin_phase(game)
 elif id in ["charter_triage","charter_recovery"]:
  var company=CHARTER_TRIAGE if id=="charter_triage" else CHARTER_RECOVERY
  var patients=["sera","oren"] if id=="charter_triage" else ["recruit_meret","recruit_linnet"]
  for unit in game.living("player"):
   var point=company[unit.id];unit.x=point.x;unit.y=point.y
   if unit.id in patients:
    unit.hp=0;game.DeathDoor.fall(game,unit)
  game.rewind.begin_phase(game)
 elif id in ["charter_wards","herald_ward"]:
  for unit in game.living("player"):
   var point=CHARTER_WARDS[unit.id];unit.x=point.x;unit.y=point.y
  if id=="herald_ward":
   for unit in game.living("enemy"):
    unit.ai="guard"
    if unit.name=="Dame Vey’s Herald":
     unit.x=19;unit.y=10
     unit.speed=1
     unit.pow+=4
     if not game.ready_equipment(unit,"gale"):return false
  game.rewind.begin_phase(game)
 elif id=="tether_staff":
  var placements={"ivo":Vector2i(9,4),"oren":Vector2i(12,6),"recruit_tem":Vector2i(12,5),"East road raider":Vector2i(13,6)}
  for unit in game.units:
   var point=placements.get(unit.id,placements.get(unit.name,game.pos(unit)))
   unit.x=point.x;unit.y=point.y
 elif id=="last_edge":
  var leader=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
  leader.x=8;leader.y=4
 elif id=="press_room":
  var positions={"mara":Vector2i(11,3),"tarin":Vector2i(11,6),"oren":Vector2i(11,7)}
  for fighter in game.living("player"):
   if positions.has(fighter.id):
    fighter.x=positions[fighter.id].x;fighter.y=positions[fighter.id].y
 elif id=="first_lesson":
  var positions={"lyra":Vector2i(7,4),"oren":Vector2i(7,5),"enemy_1":Vector2i(8,4)}
  for fighter in game.units:
   if positions.has(fighter.id):
    fighter.x=positions[fighter.id].x;fighter.y=positions[fighter.id].y
 elif id=="stand_fast":
  var positions={"lyra":Vector2i(0,0),"ivo":Vector2i(0,2),"rook":Vector2i(5,4),"enemy_1":Vector2i(9,6),"enemy_3":Vector2i(6,4)}
  for fighter in game.units:
   if positions.has(fighter.id):
    fighter.x=positions[fighter.id].x;fighter.y=positions[fighter.id].y
   if fighter.id=="enemy_3":game.ready_equipment(fighter,"iron_sword")
   elif fighter.team=="enemy":fighter.ai="guard"
 elif id=="bent_tonic_theft":
  var positions={"lyra":Vector2i(5,14),"oren":Vector2i(7,14),"nell":Vector2i(7,13)}
  var guard=game.at(Vector2i(8,14))
  for ally in game.living("player"):
   var point=positions[ally.id];ally.x=point.x;ally.y=point.y
   if ally.id=="nell":
    ally.speed=maxi(int(ally.speed),int(game.attack_speed(guard))+6)
    ally.potions=1
  game.rewind.begin_phase(game)
 elif id=="first_draw":
  var fighters=game.living("player")
  var lyra=fighters.filter(func(unit):return unit.id=="lyra")[0]
  var sera=fighters.filter(func(unit):return unit.id=="sera")[0]
  var nell=fighters.filter(func(unit):return unit.id=="nell")[0]
  var guard=game.at(Vector2i(8,14))
  lyra.x=7;lyra.y=14;sera.x=6;sera.y=14;nell.x=7;nell.y=13
  guard.hp=mini(int(guard.max_hp)/2,mini(game.forecast(lyra,guard).damage,game.forecast(sera,guard).damage))
  lyra.hp=mini(lyra.hp,game.forecast(guard,lyra).damage)
  game.rewind.begin_phase(game)
 elif id=="leader_standard":
  var positions={"lyra":Vector2i(11,4),"oren":Vector2i(12,4),"enemy_0":Vector2i(13,4)}
  for fighter in game.units:
   if positions.has(fighter.id):
    fighter.x=positions[fighter.id].x;fighter.y=positions[fighter.id].y
 elif id=="field_rallies":
  var positions={"lyra":Vector2i(7,4),"oren":Vector2i(8,4),"sera":Vector2i(6,4),"ivo":Vector2i(6,5)}
  for ally in game.living("player"):
   ally.x=positions[ally.id].x;ally.y=positions[ally.id].y
 elif id=="forecast_rain":
  var bram=game.living("player").filter(func(ally):return ally.id=="bram")[0]
  bram.x=4;bram.y=4
  game.turn=int(game.info().rain.first)
 elif id=="windscar_snow":
  var positions={"lyra":Vector2i(8,2),"bram":Vector2i(6,5),"sera":Vector2i(5,5),"ivo":Vector2i(4,5)}
  for ally in game.living("player"):game.FieldAssists.place(game,ally,positions[ally.id])
  game.FieldAssists.place(game,game.at(Vector2i(6,3)),Vector2i(9,8))
  game.turn=int(game.info().snow.first)
  game.rewind.begin_phase(game)
 elif id=="bridge_companies":
  var positions={"lyra":Vector2i(7,4),"oren":Vector2i(8,4),"ivo":Vector2i(6,4),"sera":Vector2i(6,5),"enemy_1":Vector2i(9,4),"enemy_2":Vector2i(9,3),"enemy_3":Vector2i(9,5)}
  for fighter in game.units:
   if positions.has(fighter.id):
    fighter.x=positions[fighter.id].x;fighter.y=positions[fighter.id].y
   if fighter.id in ["lyra","oren"]:fighter.hp-=7
 elif id in ["salt_wings","pier_canto","harbor_crosswinds"]:
  var bram=game.living("player").filter(func(unit):return unit.id=="bram")[0]
  bram.x=4 if id=="pier_canto" else 5;bram.y=3 if id=="pier_canto" else 4
  if id=="harbor_crosswinds":
   game.turn=int(game.info().crosswinds.first)
   var vela=game.living("player").filter(func(unit):return unit.id=="vela")[0]
   vela.x=4;vela.y=5
   game.rewind.begin_phase(game)
  if id=="pier_canto":
   var raider=game.at(Vector2i(4,7))
   if raider==null or raider.team!="enemy" or raider.weapon!="axe":return false
   raider.item="casting_axe";game.normalize_equipment(raider)
 elif id in ["three_staves","recall_patient"]:
  for member in game.living("player"):
   var point=THREE_STAVES_COMPANY[member.id]
   member.x=point.x;member.y=point.y
   if id=="recall_patient" and member.id=="sera":
    member.hp=0;game.DeathDoor.fall(game,member);member.bleed_turns=1
 elif id=="growth_study":
  var learners=game.living("player").filter(func(unit):return unit.id in ["lyra","sera","ivo"])
  for learner in learners:learner.xp=90
  var lyra=learners.filter(func(unit):return unit.id=="lyra")[0]
  lyra.hp=maxi(1,lyra.max_hp-8)
 elif id=="vesper":
  var placements={"ivo":Vector2i(3,4),"lyra":Vector2i(4,4),"enemy_6":Vector2i(5,4)}
  for fighter in game.units:
   if placements.has(fighter.id):
    fighter.x=placements[fighter.id].x;fighter.y=placements[fighter.id].y
 elif id=="bitterreed":
  var positions={"lyra":Vector2i(3,4),"oren":Vector2i(5,4),"sera":Vector2i(4,4),"ivo":Vector2i(5,5)}
  for member in game.living("player"):
   member.x=positions[member.id].x;member.y=positions[member.id].y
   if member.id=="oren":member.venom_turns=game.Conditions.VENOM_PHASES
 elif id=="cinderford_orchard":
  var placements={"lyra":Vector2i(12,9),"oren":Vector2i(13,9),"sera":Vector2i(12,10),"ivo":Vector2i(13,10)}
  game.turn=4
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
   if member.id=="ivo":member.potions=1
  for enemy in game.living("enemy"):
   if enemy.name!="Orchard raider":enemy.ai="guard"
 elif id=="cinderford_mill_dispatch":
  var placements={"lyra":Vector2i(9,7),"oren":Vector2i(8,6),"sera":Vector2i(8,7),"ivo":Vector2i(7,7)}
  game.turn=3
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):
   enemy.ai="guard"
   if enemy.name=="Mill bridge watch":enemy.hp=mini(enemy.max_hp,7)
  game.rewind.begin_phase(game)
 elif id=="cinderford_ferry":
  var placements={"lyra":Vector2i(20,12),"oren":Vector2i(13,14),"sera":Vector2i(17,14),"ivo":Vector2i(6,14)}
  game.turn=3
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):
   if enemy.name!="Ropewalk bow":enemy.ai="guard"
 elif id=="cinderford_ropewalk":
  var placements={"lyra":Vector2i(22,14),"oren":Vector2i(24,14),"sera":Vector2i(22,13),"ivo":Vector2i(21,14)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):
   enemy.ai="guard"
   if enemy.name=="Ropewalk bow":enemy.x=23;enemy.y=13
  game.civilian_tiles.pell_ropewalk=[23,14]
  game.turn=4
  game.rewind.begin_phase(game)
 elif id=="cinderford_smite":
  var placements={"lyra":Vector2i(24,14),"oren":Vector2i(23,13),"sera":Vector2i(23,14),"ivo":Vector2i(22,13)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):
   enemy.ai="guard"
   if enemy.name=="Ropewalk bow":enemy.x=25;enemy.y=16
  game.rewind.begin_phase(game)
 elif id in ["cinderford_reposition","cinderford_art_training"]:
  var placements={"lyra":Vector2i(24,13),"oren":Vector2i(24,14),"sera":Vector2i(23,14),"ivo":Vector2i(22,13)}
  var practice=id=="cinderford_art_training"
  if practice:placements.lyra=Vector2i(26,14)
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
   if practice and member.id=="lyra":member.weapon_exp=3
  for enemy in game.living("enemy"):
   enemy.ai="guard"
   if enemy.name=="Ropewalk bow":enemy.x=27;enemy.y=14
  game.rewind.begin_phase(game)
 elif id=="windscar_packet":
  var placements={"lyra":Vector2i(13,13),"silas":Vector2i(14,12),"bram":Vector2i(15,12),"sera":Vector2i(14,10)}
  game.dispatch={"carrier":"silas"}
  game.turn=3;game.phase="enemy";game.bring_in_enemy_waves()
  game.turn=4;game.phase="player"
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif id=="windscar_road_camp":
  var placements={"lyra":Vector2i(10,17),"silas":Vector2i(12,16),"bram":Vector2i(24,14),"sera":Vector2i(17,17)}
  game.turn=3;game.phase="enemy";game.bring_in_enemy_waves();game.turn=4;game.phase="player"
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
   if member.id=="lyra":member.potions=1
 elif id=="windscar_ravine_lamp":
  var placements={"lyra":Vector2i(9,20),"silas":Vector2i(11,20),"bram":Vector2i(10,20),"vela":Vector2i(11,21)}
  for member in game.living("player"):
   var tile=placements[member.id]
   if game.at(tile)!=null or game.terrain_profile(tile).move<=0:return false
   game.FieldAssists.place(game,member,tile)
  game.turn=3;game.phase="enemy";game.bring_in_enemy_waves()
  game.turn=4;game.phase="player";game.dispatch={"carrier":"bram"}
  game.scouted_ground.clear();game.scouting_reports.clear();game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="hallow_granary_screen":
  var placements={"lyra":Vector2i(10,9),"mara":Vector2i(12,9),"sera":Vector2i(11,9),"esme":Vector2i(11,10)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif id=="hallow_attendance_roll":
  var placements={"lyra":Vector2i(16,12),"esme":Vector2i(23,17),"sera":Vector2i(22,15),"rook":Vector2i(22,13)}
  var early_alarm=game.info().get("hard_enemies",[]).any(func(enemy):return enemy.get("arrival_site","")=="gallery_wicket")
  game.turn=2 if early_alarm else 3
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id=="hallow_infirmary":
  var placements={"lyra":Vector2i(29,13),"esme":Vector2i(30,13),"rook":Vector2i(30,15),"oren":Vector2i(27,16)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="outer_harbor_coffer":
  var placements={"lyra":Vector2i(17,7),"nell":Vector2i(17,8),"sera":Vector2i(15,10),"ivo":Vector2i(14,10)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  var watch=game.living("enemy").filter(func(unit):return unit.name=="Crane watch")[0]
  watch.speed=4
 elif id=="harbor_quay_lamps":
  var placements={"lyra":Vector2i(6,4),"dax":Vector2i(8,4),"sera":Vector2i(6,3),"ivo":Vector2i(7,3)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif id in ["harbor_sling_bridge","dock_casting_axe"]:
  var placements={"lyra":Vector2i(17,11),"nell":Vector2i(19,10),"sera":Vector2i(21,10),"dax":Vector2i(24,16 if id=="dock_casting_axe" else 15)}
  game.turn=5
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
   if member.id=="dax":member.potions=0
 elif id=="harbor_breakwater":
  var placements={"lyra":Vector2i(23,16),"dax":Vector2i(25,17),"nell":Vector2i(24,17),"sera":Vector2i(32,14)}
  game.turn=7;game.phase="enemy";game.bring_in_enemy_waves();game.phase="player"
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="greywood_wheel":
  var placements={"lyra":Vector2i(1,10),"oren":Vector2i(2,8),"sera":Vector2i(3,7),"ivo":Vector2i(3,6)}
  game.turn=2;game.phase="enemy";game.bring_in_enemy_waves()
  game.turn=5;game.phase="player"
  game.civilian_tiles["eda_wheel"]=[3,10]
  for unit in game.units:
   if unit.team=="player":
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
   else:
    unit.ai="guard"
    if unit.name=="Lantern patrol":unit.x=4;unit.y=10
 elif id=="greywood_charcoal_guard":
  var placements={"lyra":Vector2i(3,7),"oren":Vector2i(2,9),"tarin":Vector2i(3,9),"ivo":Vector2i(3,8)}
  game.turn=4;game.phase="enemy";game.bring_in_enemy_waves()
  game.turn=5;game.phase="player"
  game.civilian_tiles["eda_wheel"]=[3,10]
  for unit in game.units:
   if unit.team=="player":
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
   else:
    unit.ai="guard"
    if unit.name=="Lantern patrol":unit.x=4;unit.y=10
  var guard=game.at(Vector2i(2,10));var tarin=game.at(Vector2i(3,9))
  guard.hp=mini(guard.hp,maxi(1,game.forecast(tarin,guard).damage))
  game.scouted_ground.clear();game.scouting_reports.clear();game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="greywood_kiln_lamp":
  var placements={"lyra":Vector2i(3,4),"oren":Vector2i(17,11),"ivo":Vector2i(20,8),"sera":Vector2i(22,9)}
  game.turn=5;game.bring_in_enemy_waves()
  for unit in game.units:
   if unit.team=="player":
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
   elif unit.name not in ["Creek watch","Kilnbank rider"]:unit.ai="guard"
 elif id=="greywood_plank_lamp":
  var placements={"lyra":Vector2i(21,12),"oren":Vector2i(24,12),"sera":Vector2i(21,13),"ivo":Vector2i(20,11)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif creek_study:
  for unit in game.living("player"):
   var tile=GREYWOOD_RAIN_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  if id in [GREYWOOD_ENEMY_SCOUT.id,GREYWOOD_ENEMY_SEARCH.id]:
   game.turn=int(game.info().rain.first)
   game.at(Vector2i(27,8)).ai="pursue"
  if id==GREYWOOD_ENEMY_SEARCH.id:
   game.turn-=1
   game.phase="enemy"
   game.next_player_turn()
   game.FieldAssists.place(game,game.at(GREYWOOD_RAIN_COMPANY.sera),Vector2i(20,8))
  game.scouting_reports.clear()
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="reed_south_approach":
  var placements={"lyra":Vector2i(4,11),"oren":Vector2i(4,9),"ivo":Vector2i(3,10),"tarin":Vector2i(3,11)}
  game.turn=2
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif id=="reed_flour_wagons":
  var placements={"lyra":Vector2i(21,13),"mara":Vector2i(22,16),"sera":Vector2i(20,10),"tarin":Vector2i(19,12)}
  game.turn=7;game.phase="enemy";game.bring_in_enemy_waves();game.phase="player"
  game.civilian_tiles["flour_wagons"]=[22,13]
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
 elif id=="reed_two_wagon_roads":
  game.turn=3
  game.civilian_tiles["flour_wagons"]=[22,10]
  for member in game.living("player"):
   var tile=WAGON_COMPANY[member.id];member.x=tile.x;member.y=tile.y
  game.scouted_ground.clear();game.scouting_reports.clear()
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="reed_millrace_orders":
  var placements={"lyra":Vector2i(25,12),"sera":Vector2i(25,11),"mara":Vector2i(24,12),"tarin":Vector2i(11,4)}
  game.turn=8;game.phase="enemy";game.bring_in_enemy_waves();game.phase="player";game.turn=9
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id in ["reed_toll_lamp","reed_toll_relief"]:
  var placements={"lyra":Vector2i(8,4),"oren":Vector2i(7,5),"sera":Vector2i(6,2),"tarin":Vector2i(7,3),"ivo":Vector2i(7,4)}
  if id=="reed_toll_relief":game.turn=3
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  if id=="reed_toll_relief":
   game.scouted_ground.clear();game.scouting_reports.clear()
   game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="reed_command_range":
  var placements={"lyra":Vector2i(7,5),"oren":Vector2i(12,5),"sera":Vector2i(7,6),"tarin":Vector2i(10,6)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):
   enemy.ai="guard"
   if enemy.boss:enemy.hp=1
  game.rewind.begin_phase(game)
 elif id=="kingsroad_quay":
  var placements={"lyra":Vector2i(8,4),"bram":Vector2i(11,10),"faye":Vector2i(10,12),"ivo":Vector2i(14,11)}
  game.turn=4
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif id=="kingsroad_freight":
  var placements={"lyra":Vector2i(18,12),"bram":Vector2i(22,12),"sera":Vector2i(22,10),"ivo":Vector2i(21,12)}
  game.turn=5;game.phase="enemy";game.bring_in_enemy_waves();game.phase="player";game.turn=6
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif id=="kingsroad_wagon_barn":
  var placements={"lyra":Vector2i(11,4),"cassian":Vector2i(28,16),"sera":Vector2i(27,16),"bram":Vector2i(22,19)}
  game.turn=7
  for member in game.living("player"):game.FieldAssists.place(game,member,placements[member.id])
  for id_seen in ["toll_register","freight_orders"]:game.story_seen.append(game.Outcomes.token(game.chapter,id_seen))
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.unit.name=="East gate rider")
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="spell_exertion":
  var placements={"lyra":Vector2i(7,5),"oren":Vector2i(7,6),"ivo":Vector2i(8,5),"tarin":Vector2i(8,6)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
   if member.id=="tarin":
    member.hp=6;member.speed=8
  var mages=game.living("enemy").filter(func(unit):return unit.weapon=="magic" and game.pos(unit)==Vector2i(9,6))
  if mages.is_empty():return false
  var mage=mages[0]
  mage.speed=1;mage.pow=2
 elif id in ["exposing_strikes","heavy_weapon_recovery"]:
  var positions={"lyra":Vector2i(5,4),"oren":Vector2i(5,5),"sera":Vector2i(4,4),"ivo":Vector2i(4,5)}
  for member in game.living("player"):
   member.x=positions[member.id].x;member.y=positions[member.id].y
   if id=="exposing_strikes" and member.id=="oren":member.exposed=true
  var guard=game.living("enemy").filter(func(unit):return game.pos(unit)==Vector2i(6,4))
  if guard.is_empty():return false
  guard[0].speed=1;guard[0].defense=8
  if id=="heavy_weapon_recovery":game.rewind.begin_phase(game)
 elif id=="disarming_blow":
  var positions={"lyra":Vector2i(5,4),"oren":Vector2i(5,3),"sera":Vector2i(4,4),"ivo":Vector2i(4,3)}
  for member in game.living("player"):
   member.x=positions[member.id].x;member.y=positions[member.id].y
   if member.id=="oren":member.disarmed=true
  var guards=game.living("enemy").filter(func(enemy):return not enemy.get("boss",false) and enemy.weapon in ["sword","lance","axe"])
  if guards.is_empty():return false
  var guard=guards[0]
  guard.x=6;guard.y=4;guard.speed=1;guard.defense=4
 elif id=="aqueduct_cistern":
  var placements={"lyra":Vector2i(8,9),"petra":Vector2i(7,10),"bram":Vector2i(7,2),"sera":Vector2i(12,13)}
  game.turn=3
  for unit in game.units:
   if unit.team=="enemy":unit.ai="guard"
   else:
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="aqueduct_tailrace":
  var placements={"lyra":Vector2i(17,16),"petra":Vector2i(13,17),"bram":Vector2i(6,1),"sera":Vector2i(22,16)}
  game.turn=3
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):
   if enemy.name!="Tailrace keeper":enemy.ai="guard"
 elif id=="aqueduct_overflow":
  var placements={"lyra":Vector2i(34,12),"petra":Vector2i(30,14),"bram":Vector2i(6,1),"sera":Vector2i(30,15)}
  game.turn=3
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
   if member.id=="sera":member.potions=0
  game.rewind.begin_phase(game)
 elif id=="starfall_bell":
  var placements={"lyra":Vector2i(16,2),"noor":Vector2i(15,2),"galen":Vector2i(17,6),"sera":Vector2i(16,6)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="starfall_apprentice_stair":
  var members=game.living("player")
  var noor=members.filter(func(member):return member.id=="noor")[0]
  var galen=members.filter(func(member):return member.id=="galen")[0]
  var sen=game.at(game.objective_position())
  if sen==null or sen.name!="Astrologer Sen" or game.pos(sen)!=Vector2i(11,1):return false
  var positions=[Vector2i(11,3),Vector2i(10,3)]
  if not positions.all(func(tile):return game.at(tile)==null and game.terrain_profile(tile).move>0):return false
  sen.hp=6
  game.FieldAssists.place(game,noor,positions[0])
  game.FieldAssists.place(game,galen,positions[1])
  game.rewind.begin_phase(game)
 elif id=="starfall_east_grille":
  var placements={"lyra":Vector2i(19,7),"noor":Vector2i(22,5),"galen":Vector2i(21,6),"sera":Vector2i(25,5)}
  game.turn=3
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif id=="starfall_dispatch":
  var placements={"lyra":Vector2i(26,14),"noor":Vector2i(31,15),"galen":Vector2i(28,11),"sera":Vector2i(27,11)}
  game.turn=2
  for member in game.living("player"):
   var tile=placements[member.id]
   if game.at(tile)!=null or game.terrain_profile(tile).move<=0:return false
   game.FieldAssists.place(game,member,tile)
  game.rewind.begin_phase(game)
 elif id=="reddeep_quench":
  var placements={"lyra":Vector2i(14,11),"bram":Vector2i(14,12),"hale":Vector2i(10,14),"sera":Vector2i(11,12)}
  game.turn=4
  game.civilian_tiles["quench_workers"]=[17,12]
  for unit in game.units:
   if unit.team=="enemy":unit.ai="guard"
   else:
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="reddeep_armory":
  var placements={"lyra":Vector2i(2,2),"bram":Vector2i(2,4),"hale":Vector2i(4,4),"sera":Vector2i(2,5)}
  for member in game.living("player"):
   var tile=placements[member.id]
   if game.at(tile)!=null or game.terrain_profile(tile).move<=0:return false
   game.FieldAssists.place(game,member,tile)
  game.rewind.begin_phase(game)
 elif id=="reddeep_buried_cache":
  var placements={"lyra":Vector2i(11,18),"nell":Vector2i(10,17),"hale":Vector2i(12,16),"sera":Vector2i(11,16)}
  game.turn=3
  for member in game.living("player"):
   var tile=placements[member.id]
   if game.at(tile)!=null or game.terrain_profile(tile).move<=0:return false
   game.FieldAssists.place(game,member,tile)
  game.rewind.begin_phase(game)
 elif id=="reddeep_steam":
  var placements={"lyra":Vector2i(16,11),"bram":Vector2i(15,12),"hale":Vector2i(17,12),"sera":Vector2i(14,11)}
  game.turn=4
  game.civilian_tiles["quench_workers"]=[18,12]
  for unit in game.units:
   if unit.team=="enemy":unit.ai="guard"
   else:
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="reddeep_vent_crew":
  var placements={"lyra":Vector2i(24,15),"bram":Vector2i(24,16),"hale":Vector2i(16,12),"sera":Vector2i(26,12)}
  game.turn=5
  game.civilian_tiles={"quench_workers":[17,12],"vent_crew":[26,16]}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
 elif id=="reddeep_washhouse":
  var placements={"lyra":Vector2i(28,16),"bram":Vector2i(28,15),"hale":Vector2i(28,13),"sera":Vector2i(26,11)}
  game.turn=3
  for member in game.living("player"):
   var tile=placements[member.id]
   if game.at(tile)!=null or game.terrain_profile(tile).move<=0:return false
   game.FieldAssists.place(game,member,tile)
  game.rewind.begin_phase(game)
 elif id=="crown_service_moat":
  var placements={"lyra":Vector2i(6,11),"sera":Vector2i(7,12),"elian":Vector2i(6,12),"rhea":Vector2i(6,13)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="crown_night_larder":
  var placements={"lyra":Vector2i(25,12),"sera":Vector2i(6,10),"elian":Vector2i(4,7),"rhea":Vector2i(23,13)}
  game.turn=6
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
   if unit.id=="lyra":unit.potions=0
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="crown_reflector":
  var placements={"lyra":Vector2i(5,7),"sera":Vector2i(6,9),"elian":Vector2i(6,11),"rhea":Vector2i(7,10)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id=="crown_ash_stair":
  var guard=game.at(game.objective_position())
  if guard==null or not guard.get("boss",false) or game.pos(guard)!=Vector2i(12,4):return false
  var placements={"lyra":Vector2i(12,5),"sera":Vector2i(11,5),"oren":Vector2i(3,3),"ivo":Vector2i(3,4),"elian":Vector2i(6,5),"rhea":Vector2i(7,5)}
  for tile in placements.values():
   if game.at(tile)!=null or game.terrain_profile(tile).move<=0:return false
  for unit in game.living("player"):game.FieldAssists.place(game,unit,placements[unit.id])
  guard.hp=1
  game.rewind.begin_phase(game)
 elif id=="sun_ring_drainage":
  var placements={"lyra":Vector2i(3,12),"rhea":Vector2i(4,11),"oren":Vector2i(6,12),"noor":Vector2i(5,13)}
  game.turn=4
  for unit in game.units:
   if unit.team=="enemy":unit.ai="guard"
   else:
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="sun_engine_anchors":
  var placements={"lyra":Vector2i(11,4),"rhea":Vector2i(10,1),"oren":Vector2i(11,11),"noor":Vector2i(10,2)}
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
 elif id=="sun_service_steam":
  var placements={"lyra":Vector2i(24,19),"rhea":Vector2i(27,18),"oren":Vector2i(24,17),"noor":Vector2i(28,16)}
  game.turn=5
  game.story_seen.append(game.Outcomes.token(setup.chapter,"drainage_signal"))
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.unit.name!="Anchor detail")
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
 elif id=="lowwater_allied_reserve":
  var placements={"lyra":Vector2i(5,4),"oren":Vector2i(11,7),"ivo":Vector2i(5,3),"sera":Vector2i(6,4)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id=="lowwater_levee":
  var placements={"lyra":Vector2i(4,11),"oren":Vector2i(6,12),"ivo":Vector2i(5,10),"recruit_sable":Vector2i(4,12)}
  game.turn=2
  for unit in game.units:
   if unit.team=="enemy":unit.ai="guard"
   else:
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id in ["lowwater_enemy_gear","lowwater_steal_baggage"]:
  var placements={"lyra":Vector2i(5,4),"oren":Vector2i(6,4),"ivo":Vector2i(11,7),"recruit_sable":Vector2i(12,9),"nell":Vector2i(12,9)}
  for wave in game.enemy_waves:
   if wave.unit.name=="Dike raider":
    var raider=wave.unit
    if id=="lowwater_enemy_gear":raider.hp=1
    game.units.append(raider)
    break
  game.enemy_waves.clear()
  for unit in game.units:
   if unit.team=="enemy":unit.ai="guard"
   else:
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.turn=int(game.info().turn_limit)
  game.rewind.begin_phase(game)
 elif id=="lowwater_pump_yard":
  var placements={"lyra":Vector2i(5,4),"oren":Vector2i(7,18),"ivo":Vector2i(6,18),"recruit_sable":Vector2i(18,18)}
  game.turn=5
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
   if member.id=="recruit_sable":member.potions=0
  for enemy in game.living("enemy"):enemy.ai="guard"
 elif id=="needle_tailrace":
  var placements={"lyra":Vector2i(9,13),"mara":Vector2i(11,12),"sera":Vector2i(10,12),"recruit_sable":Vector2i(10,13)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="needle_lockhouses":
  var placements={"lyra":Vector2i(10,7),"bram":Vector2i(26,16),"ivo":Vector2i(14,15),"recruit_sable":Vector2i(15,16)}
  game.turn=5
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  game.civilian_tiles["lockhouse_book"]=[17,17]
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
 elif id in ["bent_drovers_cut","bent_emergency_evacuation"]:
  var exits=game.info().exits
  var chalk=exits.filter(func(gate):return gate.id=="chalk_road")[0]
  var wagon=exits.filter(func(gate):return gate.id=="wagon_road")[0]
  var placements={"lyra":game.Winch.point(chalk.position),"oren":game.Winch.point(wagon.position),"ivo":Vector2i(5,18),"recruit_sable":Vector2i(6,18)}
  var emergency=id=="bent_emergency_evacuation"
  if emergency:placements.recruit_sable=Vector2i(6,19)
  for enemy in game.living("enemy"):enemy.ai="pursue" if emergency and enemy.name=="Southfold guard" else "guard"
  for ally in game.living("player"):
   var tile=placements[ally.id];ally.x=tile.x;ally.y=tile.y
   if ally.id in ["lyra","oren"] and not game.Evac.depart(game,ally):return false
   if ally.id=="ivo":ally.hp=0;game.DeathDoor.fall(game,ally)
  if emergency:game.rewind.begin_phase(game)
 elif id in BENT_CHEST_SETUPS:
  var placements={"lyra":Vector2i(3,5),"nell":Vector2i(21,8),"sera":Vector2i(21,5),"bram":Vector2i(20,7)}
  if id=="bent_slip_through":
   placements.nell=Vector2i(21,5);placements.sera=Vector2i(20,5)
  if id=="bent_recover_chest":placements.nell=Vector2i(24,8)
  game.turn=4 if id=="bent_recover_chest" else 3
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):
   if enemy.name!="Toll chest porter":enemy.ai="guard"
   elif id in ["bent_retry_raids","bent_slip_through"]:enemy.x=25;enemy.y=9
   elif id=="bent_recover_chest":
    var site=game.Raids.holder_order(game,enemy)
    if site.is_empty():return false
    var tile=game.Raids.destination(game,site)
    enemy.x=tile.x;enemy.y=tile.y
    game.phase="enemy"
    var report=game.Raids.execute(game,enemy)
    game.phase="player"
    if report.is_empty():return false
    enemy.acted=false
   if id=="bent_slip_through" and enemy.name=="Southfold guard":enemy.x=22;enemy.y=5
  game.rewind.begin_phase(game)
 elif id=="bent_skirmisher":
  var placements={"lyra":Vector2i(8,5),"bram":Vector2i(5,6),"recruit_sable":Vector2i(6,4),"recruit_meret":Vector2i(7,7)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):
   if enemy.name!="Wagon outrider":enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id=="archive_plate_vault":
  var placements={"lyra":Vector2i(6,14),"ivo":Vector2i(6,15),"recruit_arden":Vector2i(7,15),"recruit_tem":Vector2i(7,14)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="archive_indoor_riders":
  var placements={"lyra":Vector2i(5,2),"bram":Vector2i(9,1),"una":Vector2i(6,1),"recruit_jory":Vector2i(6,2)}
  for unit in game.living("player"):game.FieldAssists.place(game,unit,placements[unit.id])
  game.rewind.begin_phase(game)
 elif id=="archive_bindery_punt":
  game.turn=3;game.phase="enemy";game.bring_in_enemy_waves()
  game.turn=4;game.phase="player"
  for member in game.living("player"):
   var tile=ARCHIVE_PUNT[member.id];member.x=tile.x;member.y=tile.y
  for foe in game.living("enemy"):
   if foe.name=="Low stair sweep":foe.x=11;foe.y=16;foe.acted=false
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="archive_service_surge":
  game.turn=4
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for member in game.living("player"):game.FieldAssists.place(game,member,ARCHIVE_INTAKE[member.id])
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="archive_anwen":
  for member in game.living("player"):
   var tile: Vector2i=ARCHIVE_ANWEN[member.id];member.x=tile.x;member.y=tile.y
  var examiner=game.at(Vector2i(12,17))
  examiner.hp=1
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="archive_marta":
  for member in game.living("player"):game.FieldAssists.place(game,member,ARCHIVE_MARTA[member.id])
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="valley_abbey_horn":
  game.turn=5
  for unit in game.living("player"):
   var tile=VALLEY_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="council_terraces":
  game.turn=3
  for unit in game.living("player"):
   var tile=COUNCIL_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id in ["council_abbey_medicine","council_infirmary_order"]:
  game.turn=3
  for member in game.living("player"):
   game.FieldAssists.place(game,member,COUNCIL_MEDICINE_COMPANY[member.id])
   if member.id=="recruit_meret":member.potions=0
  for foe in game.living("enemy"):
   if foe.name=="North signal company":game.FieldAssists.place(game,foe,Vector2i(21,6))
  game.rewind.begin_phase(game)
 elif id=="council_pilots_ferry":
  for unit in game.living("player"):
   var tile=COUNCIL_FERRY_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="archive_counterproof":
  var placements={"lyra":Vector2i(10,4),"mara":Vector2i(25,15),"nell":Vector2i(25,16),"recruit_tem":Vector2i(31,14)}
  game.turn=5
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):
   if enemy.name!="Copper courier":enemy.ai="guard"
 elif id=="archive_infirmary":
  var placements={"lyra":Vector2i(10,4),"mara":Vector2i(5,4),"nell":Vector2i(28,14),"recruit_meret":Vector2i(27,13)}
  game.turn=4
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
   if unit.id=="nell":game.award_xp(unit,1400)
  for enemy in game.living("enemy"):
   if enemy.name!="Copper courier":enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id in ["archive_shutters","archive_shutter_watch"]:
  var placements=SHUTTER_COMPANY.duplicate()
  if id=="archive_shutter_watch":
   placements.recruit_sable=Vector2i(9,16)
   placements.recruit_linnet=Vector2i(7,16)
   placements.recruit_arden=Vector2i(7,18)
   game.turn=3;game.phase="enemy";game.bring_in_enemy_waves()
   game.turn=4;game.phase="player"
   for foe in game.living("enemy"):
    if foe.name=="Low stair sweep":
     foe.x=10;foe.y=16;foe.hp=6
    else:foe.ai="guard"
   game.story_seen.append(game.site_scene_token({"id":"vault_shutter"}))
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="archive_two_fronts":
  for member in game.living("player"):
   var tile=ARCHIVE_FRONTS[member.id];member.x=tile.x;member.y=tile.y
  for pair in [[Vector2i(13,4),Vector2i(14,4)],[Vector2i(9,17),Vector2i(12,17)]]:
   var foe=game.at(pair[1])
   foe.hp=mini(foe.hp,int(game.forecast(game.at(pair[0]),foe).damage))
  game.rewind.begin_phase(game)
 elif id=="archive_cut_bridge":
  for member in game.living("player"):
   var tile=ARCHIVE_CROSSING[member.id];member.x=tile.x;member.y=tile.y
  var examiner=game.living("enemy").filter(func(unit):return unit.name=="Plate vault examiner")
  if not examiner.is_empty():examiner[0].ai="pursue"
  game.rewind.begin_phase(game)
 elif id=="archive_lamp_refuge":
  var guide=game.living("player").filter(func(ally):return ally.id=="recruit_sable")[0]
  guide.x=5;guide.y=3
  game.turn=2
  game.rewind.begin_phase(game)
 elif id=="archive_covered_retreat":
  for member in game.living("player"):
   var tile=ARCHIVE_WITHDRAWAL[member.id];member.x=tile.x;member.y=tile.y
  var tem=game.at(ARCHIVE_WITHDRAWAL.recruit_tem)
  tem.hp=0;game.DeathDoor.fall(game,tem)
  if not game.DeathDoor.rescue(game,game.at(ARCHIVE_WITHDRAWAL.recruit_arden),tem):return false
  game.rewind.begin_phase(game)
 elif id in ["council_countermarch","council_ceasefire"]:
  var placements=COUNTERMARCH_COMPANY.duplicate()
  if id=="council_ceasefire":
   var flags=game.capture_tiles()
   placements.merge({"lyra":flags[0],"recruit_jory":Vector2i(35,9),"recruit_sable":flags[1]},true)
  for member in game.living("player"):
   var tile=placements[member.id];member.x=tile.x;member.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="council_stolen_towpath":
  game.turn=6
  game.enemy_waves=game.enemy_waves.filter(func(wave):return int(wave.turn)>=game.turn or wave.get("arrive_on_defense",false))
  for member in game.living("player"):
   var tile=COUNCIL_TOWPATH_COMPANY[member.id];member.x=tile.x;member.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="steps_local_watch":
  var placements={"lyra":Vector2i(4,3),"oren":Vector2i(5,3),"sera":Vector2i(5,4),"ivo":Vector2i(4,4)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for foe in game.living("enemy"):
   foe.ai="guard"
   if foe.name=="Upper stair guard":foe.x=8;foe.y=2
  game.rewind.begin_phase(game)
 elif id=="steps_registry_lane":
  var placements={"lyra":Vector2i(6,3),"oren":Vector2i(13,2),"sera":Vector2i(17,13),"recruit_arden":Vector2i(18,13)}
  for unit in game.units:
   if unit.team=="player":
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
   elif unit.get("boss",false):unit.x=14;unit.y=3
 elif id=="steps_find_the_seam":
  var nell=game.living("player").filter(func(unit):return unit.id=="nell")[0]
  var tile=Vector2i(16,10)
  if game.at(tile)!=null or game.travel_cost(nell,game.terrain(tile))<=0:return false
  game.FieldAssists.place(game,nell,tile)
  game.rewind.begin_phase(game)
 elif id=="steps_encircle":
  for member in game.living("player"):
   var tile=STAIR_COMPANY[member.id];member.x=tile.x;member.y=tile.y
  var guard=game.living("enemy").filter(func(unit):return unit.name=="Upper stair guard")[0]
  var lyra=game.at(STAIR_COMPANY.lyra)
  if game.Encircle.flankers(game,lyra,guard).size()!=2:return false
  guard.hp=mini(guard.max_hp,int(game.forecast(lyra,guard).damage)+4)
  game.rewind.begin_phase(game)
 elif id=="steps_lunge":
  for member in game.living("player"):
   var tile=LUNGE_COMPANY[member.id];member.x=tile.x;member.y=tile.y
  var guard=game.living("enemy").filter(func(unit):return unit.name=="Upper stair guard")[0]
  var sable=game.at(LUNGE_COMPANY.recruit_sable)
  if not game.Lunge.available(game,sable,guard):return false
  game.rewind.begin_phase(game)
 elif id=="steps_procession_gate":
  var placements={"lyra":Vector2i(5,3),"recruit_arden":Vector2i(14,2),"recruit_sable":Vector2i(29,14),"recruit_linnet":Vector2i(27,15)}
  game.turn=4
  game.enemy_waves.clear()
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
 elif id=="mill_south_race":
  var placements={"lyra":Vector2i(7,13),"recruit_jory":Vector2i(9,13),"recruit_meret":Vector2i(5,13),"recruit_sable":Vector2i(4,13)}
  for unit in game.units:
   if unit.team=="enemy":unit.ai="guard"
   else:
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="mill_lamplight":
  var placements={"lyra":Vector2i(5,6),"recruit_jory":Vector2i(6,6),"recruit_meret":Vector2i(7,6),"recruit_arden":Vector2i(7,7)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id in ["mill_far_guard","mill_issued_longbow"]:
  for unit in game.living("player"):
   var tile=FAR_GUARD_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  if id=="mill_issued_longbow":
   var marksman=game.at(Vector2i(9,1))
   var sable=game.at(FAR_GUARD_COMPANY.recruit_sable)
   for other in game.living("enemy"):
    if other!=marksman:other.hp=0
   game.enemy_waves.clear()
   marksman.weapon_uses={"longbow":5}
   marksman.speed=1
   sable.speed=15
   var damage=int(game.forecast(sable,marksman).damage)
   marksman.hp=mini(marksman.max_hp,damage+1)
   if not game.can_attack(sable,marksman) or not game.can_attack(marksman,sable):return false
  game.rewind.begin_phase(game)
 elif id in ["mill_vengeance","mill_faultline"]:
  for unit in game.living("player"):
   var tile=MILL_VENGEANCE[unit.id];unit.x=tile.x;unit.y=tile.y
  var mara=game.at(MILL_VENGEANCE.mara)
  var watch=game.at(Vector2i(9,7))
  var faultline=id=="mill_faultline"
  mara.hp=11 if faultline else int(mara.max_hp)/2
  watch.hp=mini(watch.max_hp,int(game.forecast(mara,watch,false,false,false,false,-1,0).damage)+(0 if faultline else 4))
  game.rewind.begin_phase(game)
 elif id=="mill_cavalry_charge":
  for unit in game.living("player"):
   var tile: Vector2i=MILL_CHARGE[unit.id];unit.x=tile.x;unit.y=tile.y
  var jory=game.at(MILL_CHARGE.recruit_jory)
  var watch=game.at(Vector2i(9,7))
  watch.x=9;watch.y=6
  watch.speed=game.attack_speed(jory)+int(game.item_for(watch).weight)
  var one_hit=int(game.forecast(jory,watch).damage)
  watch.hp=mini(watch.max_hp,one_hit+maxi(1,one_hit/2))
  game.rewind.begin_phase(game)
 elif id=="mill_interpose":
  for unit in game.living("player"):
   var tile=MILL_INTERPOSE_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  for unit in game.living("enemy"):unit.ai="guard"
  var tem=game.at(MILL_INTERPOSE_COMPANY.recruit_tem)
  var rider=game.at(Vector2i(13,13))
  rider.speed=maxi(rider.speed,tem.speed+8)
  tem.hp=mini(tem.max_hp,int(game.forecast(rider,tem).damage)+1)
  game.rewind.begin_phase(game)
 elif id in ["mill_measured_guard","mill_quick_volley"]:
  for unit in game.living("player"):
   var tile=MILL_GUARD_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  for unit in game.living("enemy"):unit.ai="guard"
  var tem=game.at(MILL_GUARD_COMPANY.recruit_tem)
  var sable=game.at(MILL_GUARD_COMPANY.recruit_sable)
  var watch=game.at(Vector2i(9,7))
  var rider=game.at(Vector2i(13,13))
  tem.speed=maxi(tem.speed,watch.speed+8)
  rider.speed=maxi(rider.speed,sable.speed+8)
  if id=="mill_quick_volley":
   tem.hp=mini(int(tem.max_hp)/2,game.forecast(watch,tem).damage)
   watch.hp=mini(watch.max_hp,4*game.forecast(tem,watch).damage)
  game.rewind.begin_phase(game)
 elif id in ["mill_east_lease","mill_second_wind"]:
  var placements={"lyra":Vector2i(14,6),"recruit_jory":Vector2i(21,11),"recruit_meret":Vector2i(22,12),"recruit_arden":Vector2i(22,11)}
  if id=="mill_second_wind":
   placements.recruit_jory=Vector2i(17,11)
   placements.recruit_arden=Vector2i(19,10)
   game.story_seen.append(game.site_scene_token({"id":"east_mill_winch"}))
  game.turn=5 if id=="mill_second_wind" else 4
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.unit.name in ["East tally detail","Lease-road riders"])
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):
   enemy.ai="guard"
   if id=="mill_second_wind" and enemy.name=="Mill watch":
    enemy.x=22;enemy.y=10;enemy.hp=1
  game.rewind.begin_phase(game)
 elif id=="scribe_annex_skiff":
  var placements={"lyra":Vector2i(6,3),"bram":Vector2i(16,11),"recruit_tem":Vector2i(15,12),"recruit_meret":Vector2i(19,10)}
  game.turn=3;game.phase="enemy";game.bring_in_enemy_waves()
  game.turn=6;game.phase="player"
  game.civilian_tiles["late_ferry_clerk"]=[16,12]
  for unit in game.units:
   if unit.team=="enemy":
    unit.ai="guard"
    if unit.name=="Ferry warrant runner":unit.x=19;unit.y=12
   else:
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id in ["scribe_ferry_annex","scribe_escort_hold"]:
  var hold_setup=id=="scribe_escort_hold"
  var placements={"lyra":Vector2i(6,3),"bram":Vector2i(19,11),"recruit_tem":Vector2i(6,9) if hold_setup else Vector2i(18,12),"recruit_meret":Vector2i(17,12)}
  game.turn=3;game.phase="enemy";game.bring_in_enemy_waves()
  game.turn=5 if hold_setup else 7;game.phase="player"
  game.civilian_tiles["late_ferry_clerk"]=[19,11] if hold_setup else [19,10]
  for unit in game.units:
   if unit.team=="enemy":
    unit.ai="guard"
    if unit.name=="Ferry warrant runner":unit.x=20;unit.y=10
   else:
    var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  if hold_setup:
   for site in game.Readings.stations(game.info()):
    if site.id!="south_stile":game.story_seen.append(game.site_scene_token(site))
   game.rewind.begin_phase(game)
 elif id=="scribe_press_yard":
  var placements={"lyra":Vector2i(6,3),"recruit_linnet":Vector2i(28,16),"recruit_tem":Vector2i(35,16),"recruit_sable":Vector2i(29,19)}
  game.turn=5
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
   if unit.id=="recruit_linnet":unit.potions=1
  for enemy in game.living("enemy"):
   if enemy.name!="Ledger foragers":enemy.ai="guard"
 elif id=="scribe_stretcher_plank":
  var placements={"lyra":Vector2i(6,3),"recruit_meret":Vector2i(5,3),"recruit_linnet":Vector2i(5,4),"oren":Vector2i(7,3)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.turn=int(game.info().turn_limit)
  game.enemy_waves.clear()
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id=="beacon_charcoal_road":
  var placements={"lyra":Vector2i(13,14),"ivo":Vector2i(16,14),"recruit_tem":Vector2i(14,14),"recruit_sable":Vector2i(13,15)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="beacon_runa":
  for unit in game.living("player"):
   var tile=RUNA_COMPANY[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="beacon_windlass":
  var placements={"lyra":Vector2i(4,5),"ivo":Vector2i(3,4),"recruit_tem":Vector2i(4,4)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id in ["beacon_long_sight","beacon_pinning_shot"]:
  var placements={"lyra":Vector2i(24,12),"ivo":Vector2i(28,12),"recruit_sable":Vector2i(29,12),"recruit_tem":Vector2i(30 if id=="beacon_long_sight" else 31,13)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="beacon_contested_signal":
  var placements={"lyra":Vector2i(12,14),"ivo":Vector2i(13,14),"recruit_tem":Vector2i(14,14),"recruit_sable":Vector2i(16,15)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):
   if enemy.name=="Torchrush crew":
    enemy.x=18;enemy.y=14;enemy.hp=1
   else:enemy.ai="guard"
 elif id in ["beacon_east_ladder","beacon_signal_relay"]:
  var placements={"lyra":Vector2i(24,12),"ivo":Vector2i(29,13),"recruit_tem":Vector2i(29,12),"recruit_sable":Vector2i(28,15)}
  game.turn=5
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  if id=="beacon_signal_relay":
   for site in game.Fog.relay_sites(game.info()):
    if site.id in ["charcoal_lamp","widows_wick"]:game.story_seen.append(game.site_scene_token(site))
 elif id=="pale_tow_ring":
  for member in game.living("player"):game.FieldAssists.place(game,member,TOW_RING_COMPANY[member.id])
  game.rewind.begin_phase(game)
 elif id in ["pale_settling_basin","pale_counterdeck","pale_enemy_winch"]:
  var sable_tile=Vector2i(9,15) if id=="pale_counterdeck" else Vector2i(8,15) if id=="pale_enemy_winch" else Vector2i(6,13)
  var placements={"lyra":Vector2i(8,12),"bram":Vector2i(7,12),"sera":Vector2i(7,13),"recruit_sable":sable_tile}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  if id in ["pale_counterdeck","pale_enemy_winch"]:game.rewind.begin_phase(game)
 elif id=="pale_gauge_keeper":
  var placements={"lyra":Vector2i(7,7),"recruit_meret":Vector2i(8,11),"recruit_tem":Vector2i(11,8),"recruit_sable":Vector2i(11,11)}
  game.turn=2
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="pale_shutter_alarm":
  var placements={"lyra":Vector2i(8,4),"bram":Vector2i(8,5),"recruit_meret":Vector2i(7,5),"recruit_sable":Vector2i(11,9)}
  game.turn=2
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="pale_lower_patrol":
  var placements={"lyra":Vector2i(7,13),"bram":Vector2i(6,7),"sera":Vector2i(7,12),"recruit_meret":Vector2i(6,14)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.scouted_ground.clear()
  game.scouting_reports.clear()
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="pale_infirmarian":
  var placements={"lyra":Vector2i(7,13),"bram":Vector2i(6,14),"sera":Vector2i(11,12),"recruit_meret":Vector2i(14,14)}
  for unit in game.living("player"):game.FieldAssists.place(game,unit,placements[unit.id])
  game.rewind.begin_phase(game)
 elif id=="pale_hold_line":
  var placements={"lyra":Vector2i(8,8),"bram":Vector2i(11,8),"tarin":Vector2i(10,6),"recruit_sable":Vector2i(11,9)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="pale_shield_escort":
  var placements={"lyra":Vector2i(11,5),"bram":Vector2i(8,6),"sera":Vector2i(10,5),"tarin":Vector2i(11,4)}
  for unit in game.living("player"):game.FieldAssists.place(game,unit,placements[unit.id])
  game.rewind.begin_phase(game)
 elif id=="pale_tailrace_brake":
  var placements={"lyra":Vector2i(21,13),"bram":Vector2i(24,15),"sera":Vector2i(27,15),"recruit_meret":Vector2i(27,16)}
  game.turn=4
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id=="measures_south_court":
  var placements={"lyra":Vector2i(6,3),"recruit_jory":Vector2i(14,11),"sera":Vector2i(18,10),"recruit_meret":Vector2i(18,8)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="measures_delivery_yard":
  var placements={"lyra":Vector2i(5,3),"recruit_sable":Vector2i(14,2),"recruit_jory":Vector2i(24,17),"recruit_meret":Vector2i(25,17)}
  game.turn=5
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
 elif id=="measures_records_stair":
  var placements={"lyra":Vector2i(12,4),"recruit_sable":Vector2i(19,0),"recruit_jory":Vector2i(19,2),"sera":Vector2i(17,4),"enemy_0":Vector2i(18,2)}
  game.turn=int(game.Withdrawal.order(game).turn)
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.units:
   if unit.team=="enemy":unit.ai="guard"
   if not placements.has(unit.id):continue
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="lantern_outer_berths":
  var placements={"lyra":Vector2i(6,4),"oren":Vector2i(13,8),"sera":Vector2i(15,8),"recruit_meret":Vector2i(11,8)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id in ["quay_pilots_seal","quay_grain_barge"]:
  var placements={"lyra":Vector2i(6,4),"oren":Vector2i(9,7),"sera":Vector2i(27,14),"recruit_meret":Vector2i(20,17)}
  game.turn=5
  var staged=["Outer cutter crew","South quay boarder","East mast relief"]
  if id=="quay_grain_barge":
   placements.recruit_meret=Vector2i(25,5)
   staged.append("Contract swords")
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.unit.name in staged)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
  game.rewind.begin_phase(game)
 elif id=="quay_guard_break":
  game.turn=4
  game.bring_in_enemy_waves()
  var sable=game.living("player").filter(func(unit):return unit.id=="recruit_sable")[0]
  sable.x=7;sable.y=8
  var swords=game.at(Vector2i(8,8))
  if swords==null or swords.name!="Contract swords" or not game.forecast(sable,swords).break_on_hit:return false
  game.rewind.begin_phase(game)
 elif id=="quay_ferry":
  var placements={"lyra":Vector2i(6,4),"oren":Vector2i(18,8),"recruit_jory":Vector2i(19,8),"recruit_sable":Vector2i(27,10)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="quay_hooded_lamp":
  var placements={"lyra":Vector2i(6,4),"recruit_sable":Vector2i(17,9),"recruit_meret":Vector2i(18,8),"recruit_jory":Vector2i(19,8)}
  game.turn=4
  for member in game.living("player"):
   var tile: Vector2i=placements[member.id]
   game.FieldAssists.place(game,member,tile)
   if member.id=="recruit_jory":game.dispatch={"carrier":member.id}
  game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="quay_manifest":
  var placements={"lyra":Vector2i(6,4),"oren":Vector2i(10,7),"recruit_jory":Vector2i(17,8),"recruit_sable":Vector2i(27,11)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="kiln_drive_back":
  for member in game.living("player"):game.FieldAssists.place(game,member,DRIVE_COMPANY[member.id])
  var sable=game.at(DRIVE_COMPANY.recruit_sable)
  var guard=game.at(Vector2i(6,5))
  if guard==null or game.CombatArts.drive_landing(game,sable,guard)!=Vector2i(5,5):return false
  guard.max_hp=maxi(guard.max_hp,int(game.forecast(sable,guard,true).damage)*3+1)
  guard.hp=guard.max_hp
  game.rewind.begin_phase(game)
 elif id in ["kiln_tally_pen","kiln_night_watch"]:
  var positions={"lyra":Vector2i(4,7),"recruit_sable":Vector2i(9,7),"sera":Vector2i(10,8),"recruit_meret":Vector2i(10,7)}
  if id=="kiln_night_watch":
   positions.lyra=Vector2i(8,8)
   positions.recruit_sable=Vector2i(9,8)
  for unit in game.living("player"):
   var tile=positions[unit.id];unit.x=tile.x;unit.y=tile.y
  for unit in game.living("enemy"):unit.ai="guard"
  game.Civilians.advance(game)
  game.turn=4 if id=="kiln_night_watch" else 2
  if id=="kiln_night_watch":
   game.bring_in_enemy_waves()
   game.Fog.record_scouting(game)
  game.rewind.begin_phase(game)
 elif id=="kiln_renewal":
  var placements={"lyra":Vector2i(13,7),"recruit_sable":Vector2i(14,7),"sera":Vector2i(14,4),"recruit_meret":Vector2i(10,7)}
  for ally in game.living("player"):
   game.FieldAssists.place(game,ally,placements[ally.id])
   if ally.id=="recruit_meret":ally.hp=14;ally.potions=0
  for foe in game.living("enemy"):foe.ai="guard"
  var surgeon=game.at(Vector2i(12,4))
  surgeon.hp=6
  surgeon.held_tonics=0
  game.rewind.begin_phase(game)
 elif id=="kiln_surgeon_pass":
  var placements={"lyra":Vector2i(13,5),"recruit_sable":Vector2i(12,3),"sera":Vector2i(14,4),"recruit_meret":Vector2i(13,4)}
  for ally in game.living("player"):game.FieldAssists.place(game,ally,placements[ally.id])
  for foe in game.living("enemy"):foe.ai="guard"
  var surgeon=game.at(Vector2i(12,4))
  surgeon.hp=game.Surrender.limit(surgeon)
  surgeon.held_tonics=0
  game.at(Vector2i(12,5)).hp=1
  game.rewind.begin_phase(game)
 elif id=="kiln_ash_yard":
  var placements={"lyra":Vector2i(13,11),"mara":Vector2i(12,10),"sera":Vector2i(13,10),"ivo":Vector2i(12,11)}
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
 elif id=="kiln_firing_floor":
  var placements={"lyra":Vector2i(25,21),"sera":Vector2i(27,18),"recruit_meret":Vector2i(23,17),"recruit_sable":Vector2i(28,16)}
  game.turn=5
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  for enemy in game.living("enemy"):enemy.ai="guard"
 elif id=="kiln_impounded_warrants":
  var placements={"lyra":Vector2i(28,17),"sera":Vector2i(31,15),"silas":Vector2i(30,17),"recruit_meret":Vector2i(31,16)}
  game.turn=5
  game.enemy_waves=game.enemy_waves.filter(func(wave):return wave.turn>=game.turn)
  for unit in game.living("player"):
   var tile=placements[unit.id];unit.x=tile.x;unit.y=tile.y
  game.rewind.begin_phase(game)
 elif id=="aqueduct_sluice":
  var positions={"lyra":Vector2i(6,4),"petra":Vector2i(8,4),"bram":Vector2i(5,1),"ivo":Vector2i(4,1)}
  game.turn=3
  for unit in game.units:
   if unit.team=="enemy":unit.ai="guard"
   else:
    var point=positions[unit.id]
    unit.x=point.x;unit.y=point.y
 elif id=="ford_relay":
  var positions={"lyra":Vector2i(2,5),"oren":Vector2i(3,4),"sera":Vector2i(3,3),"nell":Vector2i(2,3)}
  for ally in game.living("player"):
   var tile=positions[ally.id]
   ally.x=tile.x;ally.y=tile.y
   if ally.id=="sera":ally.acted=true;ally.moved=true;ally.potions=1
 elif id=="reset_pressure":
  var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
  lyra.x=8;lyra.y=4;lyra.hp=1
 elif id=="section_retreat":
  var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
  oren.hp=0;game.DeathDoor.fall(game,oren);game.commit_casualties()
 elif id=="sacrifice":
  for unit in game.units:
   if unit.id=="oren":unit.x=8;unit.y=4;unit.hp=1
   elif unit.id=="enemy_4":unit.hp=6
 elif id=="wounded_bridge":
  for unit in game.living("player"):
   if unit.id=="oren":unit.x=3;unit.y=4;unit.hp=maxi(1,int(unit.max_hp)/4)
   elif unit.id=="ivo":unit.x=3;unit.y=5
  game.rewind.begin_phase(game)
 elif id=="guard_meter":
  var lyra=game.living("player").filter(func(unit):return unit.id=="lyra")[0]
  var oren=game.living("player").filter(func(unit):return unit.id=="oren")[0]
  lyra.x=8;lyra.y=4;oren.x=8;oren.y=5
  if not game.Pair.join(game,oren,lyra):return false
  oren.guard_marks=2
 elif id in ["rescue","shield_pair"]:
  var positions={"lyra":Vector2i(2,2),"oren":Vector2i(3,2),"ivo":Vector2i(1,2)}
  for unit in game.units:
   if positions.has(unit.id):unit.x=positions[unit.id].x;unit.y=positions[unit.id].y
 elif id=="last_rescue":
  var positions={"lyra":Vector2i(3,4),"oren":Vector2i(4,4),"ivo":Vector2i(0,4),"sera":Vector2i(1,5)}
  for unit in game.units:
   if positions.has(unit.id):unit.x=positions[unit.id].x;unit.y=positions[unit.id].y
   if unit.id=="oren":unit.hp=0;game.DeathDoor.fall(game,unit);unit.bleed_turns=1
   elif unit.id=="ivo":unit.acted=true
 elif id in ["rescue_load","field_stabilize"]:
  var positions={"lyra":Vector2i(2,5),"oren":Vector2i(3,5),"bram":Vector2i(4,5),"ivo":Vector2i(1,2)}
  for enemy in game.living("enemy"):enemy.ai="guard"
  for unit in game.living("player"):
   var point=positions[unit.id]
   unit.x=point.x;unit.y=point.y
   if unit.id=="ivo":unit.acted=true
   elif unit.id=="oren":
    unit.hp=0;game.DeathDoor.fall(game,unit);unit.bleed_turns=1
  if id=="field_stabilize":game.rewind.begin_phase(game)
 elif id in ["abbey_relief","abbey_recovery"]:
  var positions={"lyra":Vector2i(11,4),"ivo":Vector2i(1,3),"sera":Vector2i(3,3),"esme":Vector2i(2,3)}
  game.turn=3
  game.at(game.objective_position()).hp=1
  for unit in game.living("player"):
   var tile=positions[unit.id]
   unit.x=tile.x;unit.y=tile.y
   if unit.id in ["ivo","sera"]:
    unit.hp=0;game.DeathDoor.fall(game,unit);unit.bleed_turns=1
  game.rewind.begin_phase(game)
 elif id=="legacy_recruits":
  var positions={"lyra":Vector2i(2,4),"ivo":Vector2i(1,3),"sera":Vector2i(3,3),"esme":Vector2i(2,3)}
  for unit in game.living("player"):
   var cell=positions[unit.id]
   unit.x=cell.x;unit.y=cell.y
   if unit.id in ["ivo","sera"]:
    unit.hp=0;game.DeathDoor.fall(game,unit);unit.bleed_turns=1
 elif id=="aqueduct_retry":
  var positions={"ivo":Vector2i(1,3),"lyra":Vector2i(1,4),"tarin":Vector2i(1,5),
   "ari":Vector2i(2,3),"sera":Vector2i(2,4),"oren":Vector2i(2,5)}
  for unit in game.living("player"):
   var cell=positions[unit.id]
   unit.x=cell.x;unit.y=cell.y
   if unit.id in ["lyra","tarin"]:
    unit.hp=0;game.DeathDoor.fall(game,unit);unit.bleed_turns=1
 return true
