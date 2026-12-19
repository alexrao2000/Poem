extends RefCounted
## Shared names and behavior for campaign creation and live Options.
const OPTIONAL=["enemy_scouting","enemy_search","enemy_order_preview","high_ground","scaled_terrain_recovery","wounded_movement","forecast_rain","forecast_snow","crosswinds","nightfall","class_transfer","limited_promotions","promotion_weapons","variable_growth","camp_experience","camp_drills","camp_sparring","family_traditions","reedwings","field_lessons","field_rallies","command_range","armored_press","battalions","tactical_rewind","route_choices","skill_assignment","flood_surges","steam_vents","ink_seals","siege_bells","barriers","surrender","rally_song","commander_arts","commander_reserves","commander_withdrawal","convoy","fallen_kit","field_armories","enemy_gear","fatigue","rest_draughts","status_staves","staff_accuracy","field_venom","exposing_strikes","disarming_blows","support_strikes","encircle","lunge","handoffs","civilians","combat_arts","art_training","spell_exertion","heavy_weapon_recovery","treasure","enemy_tonic_theft","baggage_theft","chest_raids","supply_raids","evacuation","emergency_evacuation","consecutive","proficiency","forging","local_companies","local_watch","commander_standard","reserve_pause","ally_reserves","summoned_reserves","engine_anchors","field_ferries","contested_signals","single_roll_hits","battle_rhythm","rescue_load","field_stabilize","fog","fog_walls","fog_probe","scouting_reports","canto","enemy_canto","dismount","indoor_dismount","class_terrain","wrath","vengeance","cavalry_charge","first_draw","find_the_seam","second_wind","long_sight","bow_range_accuracy","sol","pavise","far_guard","measured_guard","quick_volley","field_maneuvers","smite","reposition","covered_retreat","interpose","hold_the_line","slip_through","last_ward","renewal","dance","trade_tonics","durability","courier","pair_up","enemy_guard_pairs","engineering","paper_runners","ink_blotting","enemy_ink_erasers","enemy_winches","partner_guard","guard_meter","weapon_break","elemental_triangle","staff_arts","field_talks"]
const SWITCHES=[
 {"key":"nightfall","name":"Nightfall","text":"On marked battlefields, night falls at the start of the scheduled turn when Fog and scouting is enabled. Scouts on both sides see one tile less. Signal lamps keep their full range."},
 {"key":"high_ground","name":"High ground","text":"On marked ridges, grounded fighters gain 15 hit and 2 damage when attacking downhill. Attacking uphill costs 15 hit. Airborne fighters ignore the difference."},
 {"key":"wounded_movement","name":"Wounded movement","text":"Standing fighters at a quarter of their maximum HP or less lose 1 movement. Both armies recover their usual range as soon as they heal above that threshold."},
 {"key":"scaled_terrain_recovery","name":"Scaled terrain recovery","text":"At the start of each player turn, strongholds and sanctuaries restore one fifth of the standing occupant’s maximum HP, rounded down to at least one. Applies to both armies."},
 {"key":"forecast_rain","name":"Forecast rain","text":"Plain ground costs two movement during a scheduled storm. Roads and bridges stay at one. Heavy rain can also shorten scouting range, as at Greywood."},
 {"key":"forecast_snow","name":"Snowdrifts","text":"Marked drifts cost one extra movement during a scheduled snowfall. Both armies use the same costs and flying units cross the drifts freely."},
 {"key":"crosswinds","name":"Crosswinds","text":"During scheduled gusts, reedwings on either side spend one extra movement when they enter marked tiles."},
 {"key":"class_transfer","name":"Class transfers","text":"Before promotion, each recruit can take one new class at the war council. Preview its stats and weapon. The transfer lasts for the rest of the campaign."},
 {"key":"limited_promotions","name":"Limited promotions","text":"Advanced training spends one seal. The company receives one at the start of each section unless the campaign author sets a different allowance."},
 {"key":"promotion_weapons","name":"Promotion weapons","text":"Standard Bearers can learn lances and Pathfinders can learn swords. Change weapons at camp or on the field. Learned weapons stay available when this rule is switched off."},
 {"key":"variable_growth","name":"Variable stat growths","text":"Level-up gains follow each recruit’s class or authored odds. A level keeps the same rolls within a campaign. Company records show the chances."},
 {"key":"camp_experience","name":"Camp experience","text":"Chapter victories bank experience for training at the war council. Open a recruit’s record to spend enough for one level, or use what remains. The company can bank up to 300 XP."},
 {"key":"camp_drills","name":"Camp drills","text":"With Camp experience enabled, spend 75 company XP at the war council to permanently raise one chosen stat. HP rises by 2. Power, Defense, Resistance and Speed rise by 1."},
 {"key":"camp_sparring","name":"Camp practice bouts","text":"Choose one recruit at the war council for a practice exchange with loaned weapons. Wins and draws earn experience. With Camp forging on, challenge the keeper for an ingot."},
 {"key":"family_traditions","name":"Family traditions","text":"At the war council, an heir chooses one technique from an elder’s notebook. Matching weapons also pass down a share of earned practice. Fallen elders leave their notebooks with the company."},
 {"key":"reedwings","name":"Reedwing riders","text":"Choose a reedwing for a Rider at camp. It can cross deep water, forest and hill for one movement each. Bows triple their weapon might against it. Mounts are set at deployment for both armies."},
 {"key":"field_lessons","name":"Battlefield lessons","text":"Each recruit can use one action per battle to teach an adjacent partner at support rank C or higher. Their class determines the lesson. The partner can act normally and keeps the technique through enemy phase."},
 {"key":"field_rallies","name":"Company rally orders","text":"Vanguards, Rangers and Wardens spend an action to give allies within two tiles a defense, accuracy or resistance bonus. Each ally can take one order, lasting until the next player phase."},
 {"key":"command_range","name":"Command range","text":"Standing Lyra and enemy commanders give nearby troops 10 Hit within three tiles. A commander who falls, is carried or falls asleep stops giving orders. The bonus applies once per fighter."},
 {"key":"armored_press","name":"Armored command press","text":"Deploy a four-square command press on marked maps. Each intact section adds four defense and resistance to its captain. Break all three to silence retaliation. The captain can still attack on enemy phase."},
 {"key":"battalions","name":"Battalions and gambits","text":"Assign one of three field companies to a recruit at the war council. Each company can execute one area order per battle. Preview the affected fighters before giving the order."},
 {"key":"tactical_rewind","name":"Tactical rewinds","text":"Recall the start of your current player phase twice per battle from the battle menu. A permanent loss closes that phase to recall. Enabling this rule in battle takes effect at the next player phase."},
 {"key":"route_choices","name":"Campaign route choices","text":"At a fork, lead one operation and leave the other to local crews. The roads meet again with different witnesses and enemy reserves. A choice already made stays in force."},
 {"key":"skill_assignment","name":"Assign combat skills","text":"Prepare one skill per recruit at the war council, or two from level ten. Whole-army Wrath, Sol and Pavise still apply once when enabled separately."},
 {"key":"flood_surges","name":"Flood surges","text":"High water sweeps marked squares after forecast enemy phases. Both armies can cross between surges. Exposed fighters lose HP down to a minimum of one. Carried companions stay sheltered."},
 {"key":"steam_vents","name":"Steam vents","text":"Marked grates discharge after forecast enemy phases. Grounded fighters on those tiles lose HP down to a minimum of one. Finish an action at the marked valve to stop the bursts."},
 {"key":"ink_seals","name":"Ink seals","text":"At the end of the enemy phase, a seal binds the first grounded fighter left on its tile. They can fight from that square through their next phase. Restore clears the ink."},
 {"key":"siege_bells","name":"Siege stations","text":"Either army can use a fixed station with limited ammunition. Tide bells strike at three to six tiles. Bow wielders can fire a windlass at four to eight tiles."},
 {"key":"barriers","name":"Breakable walls","text":"Strike a marked wall to open a route. Break a marked deck to close a crossing to both armies. Axes and magic remove two strength. Other attacking weapons remove one. Pursuing enemies can break walls for a shorter route."},
 {"key":"surrender","name":"Field surrender","text":"Two adjacent allies can accept an ordinary foe’s surrender at one-third HP or less. Offer safe conduct for a reserve report, or claim a specialty weapon for the convoy on victory."},
 {"key":"rally_song","name":"Millwheel Round","text":"Once per battle, a Warden can sing to refresh all adjacent spent allies except Wardens and Duelists. Silence prevents singing. The song spends the singer’s action."},
 {"key":"commander_withdrawal","name":"Commander withdrawal","text":"On marked battles the enemy commander heads for an exit at the appointed phase. Block the exit or take the objective while they are away."},
 {"key":"commander_arts","name":"Commander combat arts","text":"Enemy commanders weigh a single HP-cost strike against their regular attack and the counter they risk. Inspect a commander to see their art and its price."},
 {"key":"convoy","name":"Supply convoy and trading","text":"The company receives one spare of each new specialty weapon or staff. Carry three per recruit. Trade with adjacent allies in battle. The fighter giving the order spends their action."},
 {"key":"fallen_kit","name":"Recover fallen allies’ gear","text":"With Permadeath and Supply convoy enabled, win the field to recover fallen allies’ specialty gear with its remaining uses and upgrades. The company leaves the gear behind when it evacuates or retreats."},
 {"key":"field_armories","name":"Field armories","text":"With Supply convoy enabled, visit an armory during battle. The visitor buys one item with forge ingots and spends their action. The gear goes into their pack."},
 {"key":"fatigue","name":"Campaign fatigue","text":"Each weapon strike adds one fatigue and each staff action adds two. Recruits at their limit must sit out a chapter. Resting clears fatigue. Lyra can always lead."},
 {"key":"rest_draughts","name":"Rest draughts","text":"With Campaign fatigue on, spend one shared draught per section in an exhausted recruit’s company record. It clears their fatigue so they can deploy. Unused draughts expire at the next section."},
 {"key":"status_staves","name":"Status staves and cures","text":"Use staves to silence, freeze or sleep opponents. Discord confuses a rank-and-file foe. Wither lowers maximum HP. Restore cures these effects."},
 {"key":"staff_accuracy","name":"Staff accuracy","text":"Hostile invocations can be resisted. Caster power raises their displayed hit chance. The target’s resistance and Ward reduce it. Resistance still spends the action and a use when durability is on."},
 {"key":"field_venom","name":"Venom weapons","text":"A Bitterreed bow inflicts venom on a damaging hit. Victims lose up to four HP after each of their next two phases. A Mending staff can cure them with Restore. Both armies can use venom."},
 {"key":"exposing_strikes","name":"Exposing strikes","text":"An initiating Dueling blade fighter who lands a damaging hit gives a surviving target −3 defense after the exchange. The effect lasts through the target’s next phase. A Mending staff can clear it with Restore."},
 {"key":"disarming_blows","name":"Disarming blows","text":"The Hookguard sword can spend four HP on Disarming Blow. A damaging hit disables a surviving foe’s physical weapon after combat, through their next phase. Restore can clear it. Commanders and spell users are immune."},
 {"key":"support_strikes","name":"Adjacent support strikes","text":"An unpaired neighbor can add a half-damage strike after the opener, once per friendly phase. Both armies can assist. The combat forecast names the helper and shows the order."},
 {"key":"encircle","name":"Encircle formations","text":"Put three ready allies with melee weapons on three sides of a foe. Choose Encircle for one guaranteed strike with six extra damage. All three allies spend their action. A surviving foe can counter."},
 {"key":"lunge","name":"Lunge attacks","text":"Choose Lunge in an adjacent melee forecast. If you deal damage and both fighters survive, exchange squares. Either fighter must be able to enter the other square. Commanders hold their ground. Lunge spends your mounted retreat. Mobile foes can use it to take cover or claim a defended tile."},
 {"key":"handoffs","name":"Partner and patient handoffs","text":"Two adjacent allies can pass a paired fighter or carried patient directly between them. The one issuing the command spends their action. A new formation must brace again."},
 {"key":"civilians","name":"Escort civilians","text":"Civilians move one square toward shelter after each enemy phase. An adjacent ally protects them from capture by armed foes. A blocked road can hold them up."},
 {"key":"combat_arts","name":"HP-cost combat arts","text":"Choose an art on the attack forecast. The fighter pays HP to make one deliberate strike. Arts replace brave and speed follow-ups. A foe may still counter."},
 {"key":"art_training","name":"Combat art training","text":"Allies earn family practice with each strike. Rank D unlocks ordinary arts and rank C unlocks specialty weapon arts. Enable the relevant art rules to use them."},
 {"key":"heavy_weapon_recovery","name":"Heavy weapon recovery","text":"Initiating with a Tempered sword, Gatekeeper pike, Kiln pike or Breaker axe leaves the fighter with −2 Defense and Resistance after combat. They recover at the start of their next phase. Both sides use this rule."},
 {"key":"spell_exertion","name":"Spell exertion","text":"An offensive spell spends HP each time the caster releases it, even on a miss. Costs vary by folio. Both armies need enough HP to pay and keep one in reserve. Staves are unaffected."},
 {"key":"commander_reserves","name":"Commander health reserves","text":"Marked commanders restore their reserve HP when first reduced to zero. Excess damage does not carry over. The exchange continues and the reserve is spent for the battle."},
 {"key":"treasure","name":"Locks, keys and theft","text":"Defeat a keyholder or steal their key. A Duelist can also pick a chest directly. Faster Duelists and Corsairs may steal enemy keys and spare tonics. Chest ingots fund camp forging."},
 {"key":"enemy_tonic_theft","name":"Enemy tonic theft","text":"With Locks, keys and theft enabled, marked enemy Duelists and Corsairs can take one tonic from a slower adjacent ally. They can drink it when wounded. A faster recruit can steal it back."},
 {"key":"baggage_theft","name":"Steal enemy baggage","text":"With locks, enemy gear, and the convoy enabled, a faster adjacent Duelist or Corsair can take an enemy’s marked spare. It goes into a free pack slot."},
 {"key":"chest_raids","name":"Enemy chest raids","text":"With Locks, keys and theft enabled, keyholders with raid orders take the chest and head for the marked exit. Defeat them or accept their surrender before they escape to recover the contents."},
 {"key":"supply_raids","name":"Raids on supply posts","text":"A named enemy can make for a marked supply post. Finish an allied action there to secure the supplies first. The result can change later chapter scenes."},
 {"key":"evacuation","name":"Evacuation objectives","text":"On marked maps, leave through the posted exits with every surviving ally. Carry wounded companions out. After the first departure, finish the withdrawal even if the switch is turned off."},
 {"key":"emergency_evacuation","name":"Emergency withdrawal","text":"At an evacuation exit, the last standing ally can leave stranded wounded behind. The preview names each ally and shows their loss or recovery before you commit."},
 {"key":"consecutive","name":"Consecutive weapon strikes","text":"The dueling blade, willow lance and recurve bow strike twice before retaliation when initiating. A fast wielder may strike twice again. Each strike uses durability."},
 {"key":"proficiency","name":"Weapon proficiency","text":"Each strike, heal or staff invocation builds the user’s rank. Advanced equipment requires training. Weapon ranks improve hit. Staff ranks C and A each add one healing."},
 {"key":"forging","name":"Camp forging","text":"Spend shared ingots in the arsenal to improve an individual recruit’s weapon or staff. Start with two ingots and receive one for each chapter advanced."},
 {"key":"local_watch","name":"Local watch patrols","text":"A local company earned by an earlier deed defends its post as a green unit. It moves and attacks after your orders, before the enemy phase."},
 {"key":"local_companies","name":"Local companies hold standards","text":"Earlier battlefield deeds can rally local companies to a secondary standard. Enemy occupation interrupts their hold. Your army must take the primary standard."},
 {"key":"commander_standard","name":"Leader claims the primary standard","text":"On seize maps the company leader must deploy and occupy the primary standard. Other allies can hold secondary standards. A final fall loses this battle. If the leader is absent, the change takes effect at the next deployment."},
 {"key":"ally_reserves","name":"Allied reserves","text":"A recruit left off the starting formation can join on a marked player phase. Keep the landing clear and complete the chapter’s signal when required."},
 {"key":"reserve_pause","name":"Reinforcements wait on arrival","text":"New enemy reserves stay in place through their first enemy phase. They can counter if attacked. This applies to reinforcements that arrive after the switch is enabled."},
 {"key":"summoned_reserves","name":"Enemy summons","text":"On authored maps, enemy casters call reserves onto marked tiles. Defeat the caster to prevent the summons. Silence, Sleep or occupying the mark buys time."},
 {"key":"engine_anchors","name":"Engine anchors","text":"Active anchors add three attack each to the linked commander’s magic. Spending an action at an anchor releases it for the rest of the campaign."},
 {"key":"field_ferries","name":"Field ferries","text":"Spend an action at a marked berth to cross with your companion or patient. The boat stays at that berth until someone brings it back or calls it from the other side."},
 {"key":"enemy_gear","name":"Recover enemy gear","text":"With the convoy enabled, marked foes carry a spare weapon or staff. Defeat them and win the battle to keep the spare."},
 {"key":"fog","name":"Fog and scouting","text":"On battlefields with fog of war, the company moves through scouted ground. Allies normally see three tiles and Rangers see two farther. Raising a lantern spends an action for three extra tiles of sight until the next player phase."},
 {"key":"contested_signals","name":"Contested signal lamps","text":"With fog on, enemy pursuers can spend an action to darken unguarded relay lamps and any other lamp marked contestable. Finish an allied action there to restore the light."},
 {"key":"fog_walls","name":"Walls block scouting","text":"With Fog and scouting on, walls hide the ground behind them from ground scouts and hand lanterns. Airborne scouts, signal lamps and Lantern staff light reach over walls."},
 {"key":"fog_probe","name":"Advance into fog","text":"With Fog and scouting on, allies can try the teal movement tiles beyond sight. Meeting a hidden enemy stops the ally on the last open tile and spends their action."},
 {"key":"scouting_reports","name":"Scouting reports","text":"With Fog and scouting on, hollow diamonds on the field map mark enemies last seen on that square. A fresh sighting replaces the report, and scouting an empty square clears it."},
 {"key":"enemy_scouting","name":"Enemy scouting","text":"During fog, enemies share sight and plan attacks against fighters their company can see. Enemy scouts use the same terrain and weather sight rules."},
 {"key":"enemy_search","name":"Search last sightings","text":"With Enemy scouting on, pursuers who lose sight of the company can move toward the last reported tile on their next phase."},
 {"key":"enemy_order_preview","name":"Enemy order preview","text":"On clear maps, inspect an enemy to preview their move and intended action at the start of the hostile phase. Earlier enemy orders can change the plan."},
 {"key":"canto","name":"Mounted retreat (Canto)","text":"After initiating combat, a surviving allied Rider may spend unused movement to reposition once. Terrain and carried allies still cost movement."},
 {"key":"enemy_canto","name":"Enemy mounted retreat","text":"After initiating an attack, mobile enemy Riders use their remaining movement to leave more of the company’s attack ranges. Riders also avoid an incoming flood when possible."},
 {"key":"indoor_dismount","name":"Indoor dismount","text":"On marked maps, Riders from both armies fight on foot and cannot remount. They lose two movement and Canto while inside."},
 {"key":"dismount","name":"Dismount Riders","text":"An allied Rider can spend an action getting off or back on their horse. On foot they lose two movement and Canto, cross brush like infantry, and take ordinary damage from anti-cavalry weapons."},
 {"key":"field_talks","name":"Battlefield conversations","text":"Adjacent allies can talk. Some conversations require a marked meeting tile. A named ally can also recruit certain opponents. If a prospective recruit falls with permadeath enabled, the company loses them."},
 {"key":"staff_arts","name":"Staff invocations","text":"Waymark recalls, Solace wards, and Horizon warps. Tether draws enemies closer. Commons heals groups. A Mirror decoy draws one enemy pursuer’s attack. Latch opens gates with Gates and drawbridges enabled. Rivet repairs gear with Weapon durability enabled. Invocations spend an action. With durability on, Gather light spends two uses and the others spend one."},
 {"key":"partner_guard","name":"Partner guard","text":"A paired lead may spend an action to brace together. Their partner blocks the next hit before the next friendly phase. A miss leaves the guard ready."},
 {"key":"guard_meter","name":"Partner guard meter","text":"With Pair up and Partner guard enabled, a pair earns one mark after each combat exchange. Three marks prime the next guard. The marks carry through turns and reset when the formation changes."},
 {"key":"single_roll_hits","name":"One-roll weapon accuracy","text":"The displayed hit chance becomes the actual chance per weapon strike. Both armies use one roll for attacks, counters and support strikes."},
 {"key":"battle_rhythm","name":"Battle rhythm","text":"Each fighter’s weapon Hit and Avoid rise and fall by up to 10 points over eight turns. Both armies have individual cycles. Inspect a fighter to see this turn and the next."},
 {"key":"elemental_triangle","name":"Elemental spell matchups","text":"Ember beats Gale, Gale beats Thunder, and Thunder beats Ember. When both fighters can cast from their equipped folios, the favored spell gains 15 Hit and 1 damage and the other loses the same."},
 {"key":"weapon_break","name":"Weapon triangle break","text":"Landing a damaging opening strike with weapon advantage prevents retaliation for this exchange. Either army can inflict break, including with reversal weapons."},
 {"key":"first_draw","name":"First draw","text":"On either side, sword Duelists at half HP or below take their first legal counter before the attacker. The forecast shows who strikes first."},
 {"key":"second_wind","name":"Second wind","text":"Sword Dancers, Outriders and Pathfinders can move and act again after defeating a foe with a solo attack, once per player phase. Paired attacks, support strikes and Encircle disable it."},
 {"key":"long_sight","name":"Long sight","text":"Sharpshooters who hold position can initiate a bow attack one tile beyond the equipped range on the player phase. The farther shot has 20 less accuracy."},
 {"key":"bow_range_accuracy","name":"Bow Accuracy at Range","text":"Both armies lose 9 Hit for each tile a bow shoots beyond two. At the extra Long sight tile, use the larger of the two penalties."},
 {"key":"engineering","name":"Gates and drawbridges","text":"Finish an action at a winch to open its gate or lower a footbridge. At a floodgate, choose Lower the floodgate deck to spend an action. Both armies can use the new route until the next deployment."},
 {"key":"paper_runners","name":"Paper runners","text":"Once per manuscript battle, a Warden can fold a scout onto an adjacent clear tile. The scout can draw a crossing and tears if hit."},
 {"key":"ink_blotting","name":"Blot out ink roads","text":"With field engineering enabled, spend an action on either bank of a scouted, empty ink road to blot it out. The original inkwell can redraw it."},
 {"key":"enemy_winches","name":"Enemy drawbridge crews","text":"A named enemy can spend an action at the far winch to lower a marked drawbridge. If the winch lifts a second span, anyone still on it keeps the decks from moving. Gates and drawbridges must be enabled."},
 {"key":"enemy_ink_erasers","name":"Enemy ink erasers","text":"On storybook maps with field engineering enabled, a named enemy can spend an action on the far bank to erase an empty ink road. Guard the landing or redraw it at the inkwell."},
 {"key":"pair_up","name":"Pair up","text":"Join an adjacent ally on their tile. The supporting class grants +2 attack, defense, resistance or speed. Changing lead or separating spends the formation’s action."},
 {"key":"enemy_guard_pairs","name":"Enemy guard formations","text":"On marked battlefields, shield escorts deploy on their leader’s tile. A full guard blocks one hit. The pair earns another mark after each exchange that leaves its guard unused."},
 {"key":"courier","name":"Courier objectives","text":"On a chapter with a dispatch, recover it from the marked tile and carry it to the receiving station. Allies can pass it along. A fallen courier drops it."},
 {"key":"durability","name":"Weapon and staff durability","text":"Advanced weapons wear on each strike and staves on each heal. Both armies draw basic spares at the next friendly phase. Each recruit can repair one item per chapter at camp."},
 {"key":"field_maneuvers","name":"Shove and swap","text":"Spend an action to push an adjacent ally one tile into open ground or exchange places with them. Carried patients travel with their carrier."},
 {"key":"smite","name":"Smite","text":"Knights and Corsairs spend an action to send an adjacent ally two tiles away. They can clear one tile of water. Both tiles must be scouted and the landing must be clear."},
 {"key":"reposition","name":"Reposition","text":"Spend one action to move an adjacent grounded ally to the square on your other side. The landing must be open and scouted."},
 {"key":"covered_retreat","name":"Covering withdrawal","text":"Spend a ready ally’s action to step back and bring an adjacent ally into the vacated square. Both must be able to enter their landing tiles. Paired allies and carried patients move with them."},
 {"key":"interpose","name":"Interpose","text":"A grounded Knight can spend an action to protect one adjacent ally without a partner. While they stay adjacent, the Knight blocks the first landed strike in enemy-initiated combat and pays one fifth of their maximum HP, rounded up. The Knight must have HP left afterward."},
 {"key":"hold_the_line","name":"Hold the line","text":"A grounded foe ends movement on entering a square beside a standing Knight. They can attack from that square. Flyers and lone Duelists using Slip through can cross the line."},
 {"key":"slip_through","name":"Slip through","text":"A lone Duelist on either side can move through ordinary foes in sight and stop on open ground. Commanders and armored presses block the route. Unseen foes can still stop a blind advance."},
 {"key":"last_ward","name":"Last ward","text":"Once per battle, a Warden on either side who has at least 2 HP survives a lethal weapon hit at 1 HP. A later hit can take them down."},
 {"key":"renewal","name":"Renewal","text":"Uncarried Wardens on either side recover one fifth of their current maximum HP at the start of their own phase, rounded down. A fallen or downed Warden still needs help."},
 {"key":"dance","name":"Dance","text":"A Duelist can spend an action to give an adjacent ally another move and action. Other Duelists cannot receive a dance."},
 {"key":"trade_tonics","name":"Pass field tonics","text":"Spend an action to give one tonic to an adjacent ally. Each ally can hold two."},
 {"key":"class_terrain","name":"Class terrain costs","text":"Rangers cross forest and Corsairs cross hills for 1 movement. Riders spend 3 movement in forests and hills."},
 {"key":"wrath","name":"Wrath","text":"At half health or lower, a fighter gains 20 critical points. Both armies use this rule."},
 {"key":"vengeance","name":"Vengeance","text":"A Corsair who starts an ordinary axe attack at half HP or below gains one attack per three missing HP, up to eight. Both armies can use it."},
 {"key":"find_the_seam","name":"Find the seam","text":"On their turn, a Duelist’s landed ordinary sword hit against an adjacent foe has a 25% chance to ignore half the foe’s base Defense. Either army can use it."},
 {"key":"cavalry_charge","name":"Cavalry charge","text":"Mounted Riders who ride at least three straight tiles and start an adjacent lance attack directly ahead gain four speed for deciding follow-ups. Both armies can charge."},
 {"key":"sol","name":"Sol","text":"A critical hit restores half the damage actually dealt to the attacker, rounded down."},
 {"key":"pavise","name":"Pavise","text":"An unmoved Knight takes half damage from swords, axes and lances. Magic and bows bypass the guard."},
 {"key":"far_guard","name":"Far guard","text":"A Bastion who holds position halves bow and magic damage from two or more tiles away."},
 {"key":"measured_guard","name":"Measured guard","text":"When a Knight who holds position defends, both fighters lose their follow-up strikes. Both armies can use the guard. Opening consecutive strikes still apply."},
 {"key":"quick_volley","name":"Quick volley","text":"When a Ranger at half HP or below initiates, their follow-up arrows come before the ordinary counter. Either army can use it. First draw still goes first."},
 {
  "key": "action_saves",
  "name": "Save every action",
  "text": "Commit movement and combat before animation. No movement undo. With permadeath, deaths survive retries."
 },
 {
  "key": "death_door",
  "name": "Death’s door & rescue",
  "text": "Downed allies have two player turns for rescue or staff healing. Carrying pauses the countdown and normally costs 2 movement."
 },
 {"key":"rescue_load","name":"Rescue loads","text":"Carrying costs two movement. Add one for a Knight patient and subtract one when the rescuer is mounted."},
 {"key":"field_stabilize","name":"Stabilize wounds","text":"With Death’s door on, spend one action and one field tonic beside a downed ally on their last phase. They remain on the ground and gain one more player phase, once per fall."},
 {
  "key": "section_restarts",
  "name": "Restart the current section",
  "text": "With permadeath enabled, retries return to the current section’s opening chapter. Deaths and legacy supplies remain. Relief recruits arrive at section breaks."
 },
 {
  "key": "reset_pressure",
  "name": "Enemies prepare after resets",
  "text": "Enemies start with two tonics. Retries add stats, spend tonics and give raiders another move before deployment. Chest and supply raids can start an enemy phase earlier. Lyra must deploy. Her fall ends the attempt."
 },
 {
  "key": "hard_campaign",
  "name": "Harder enemy forces",
  "text": "On the next deployment: enemies gain health, attack, speed and later defense. Later garrisons also field healers."
 },
 {
  "key": "death_legacies",
  "name": "Death events & legacy supplies",
  "text": "With permadeath: each loss grants a supply credit. A first Warden or Ranger loss can bring a new recruit into the company."
 },
 {
  "key": "sacrifice_cost",
  "name": "Sacrifice costs & openings",
  "text": "Returning allies start attempts through the next chapter 4 HP down, with one tonic. The first fall per recruit in a chapter gives survivors +2 attack through the next player turn."
 }
]

const RELEASE_FIELD_RULES=["fog","fog_walls","fog_probe","scouting_reports","enemy_scouting","enemy_search",
 "engineering","enemy_winches","field_ferries","courier","evacuation","civilians","flood_surges","steam_vents",
 "forecast_rain","forecast_snow","crosswinds","nightfall","contested_signals","siege_bells","barriers","high_ground",
 "surrender","treasure","chest_raids","supply_raids","convoy","fallen_kit","durability","canto","enemy_canto",
 "indoor_dismount","field_talks","staff_arts","status_staves","reserve_pause","ally_reserves","engine_anchors",
 "armored_press","commander_reserves","commander_withdrawal","commander_standard","route_choices","reedwings",
 "trade_tonics","field_stabilize","rescue_load"]

static func release_preset(permanent: bool,hard: bool,featured: Dictionary={}) -> Dictionary:
 var preset={"permadeath":permanent}
 for setting in SWITCHES:
  preset[setting.key]=setting.key in RELEASE_FIELD_RULES or featured.get(setting.key,false)
 preset.death_door=true
 preset.action_saves=permanent
 preset.section_restarts=permanent
 preset.tactical_rewind=not permanent
 preset.hard_campaign=hard
 return preset

static func matches_search(keywords: String,words: PackedStringArray) -> bool:
 var searchable=keywords.to_lower()
 for word in words:
  if not searchable.contains(word):return false
 return true

static func enabled(game,key: String) -> bool:
 return game.trials.flags[key] if game.trials.flags.has(key) else game.get(key)

static func set_enabled(game,key: String,value: bool):
 if game.trials.flags.has(key):game.trials.flags[key]=value
 else:game.set(key,value)
 if key=="indoor_dismount":game.Riding.refresh_field(game)
 var condition={"field_venom":"venom_turns","exposing_strikes":"exposed","heavy_weapon_recovery":game.Conditions.OVEREXTENDED}.get(key,"")
 if not condition.is_empty() and not value:
  for unit in game.units+game.evacuated:unit.erase(condition)
  for unit in game.rewind.opening.get("units",[]):unit.erase(condition)
 if key=="status_staves" and not value:
  for unit in game.units+game.evacuated+game.rewind.opening.get("units",[]):game.Conditions.clear_wither(unit)

static func snapshot(game) -> Dictionary:
 var values={"permadeath":game.permadeath}
 for setting in SWITCHES:values[setting.key]=enabled(game,setting.key)
 return values

static func preparation_lines(game) -> Array[String]:
 var lines: Array[String]=[]
 if game.Riding.restricted(game):lines.append("Horses wait outside · Riders deploy on foot")
 if game.trials.flags.limited_promotions:lines.append("Training seals held · %d"%game.training_seals_remaining())
 if game.trials.flags.camp_experience:lines.append("Camp experience · %d XP"%game.camp_experience)
 if game.Fatigue.draughts_enabled(game):lines.append("Rest draughts · %d left this section"%int(game.Fatigue.draught_available(game)))
 if game.trials.flags.camp_sparring:
  lines.append("Practice bout complete" if game.sparring_receipts.has(str(game.chapter)) else "Practice bout available in the company record")
 if game.permadeath and game.trials.flags.section_restarts:
  var rally=game.trials.section_start(game.chapter)
  lines.append("Section %d · Rally point Chapter %02d"%[game.trials.section_index(game.chapter)+1,rally+1])
 if game.trials.flags.reset_pressure:
  var enemies=game.trials.enemy_modifiers(game.chapter)
  var stock=int(enemies.held_tonics)
  lines.append("Enemy pressure %d / 10 · %d held tonic%s per enemy"%[game.trials.pressure,stock,"" if stock==1 else "s"])
  if enemies.raiders_advance:lines.append(raider_preparations(enemies.raider_moves))
 for order in raid_orders(game,true):
  lines.append("%s seeks %s from enemy phase %d."%[order.raider,order.target,order.turn])
 for site in game.Treasure.unopened(game):
  if site.chest.has("delivery"):
   lines.append("%s at (%d, %d) · Key held by %s"%[site.chest.name.capitalize(),site.position[0],site.position[1],site.chest.keeper])
 if game.info().has("reserve_routes"):
  for reserve in game.enemy_formation():
   var alternate=game.ReserveOrders.alternate_arrival(game.info(),reserve.get("name",""),game.story_seen)
   if not alternate.is_empty():
    var tile=alternate.position
    var arrival=game.ReserveOrders.arrival_text(game.reinforcement_schedule(reserve,game.info()))
    lines.append("%s · %s at (%d, %d)"%[reserve.name,arrival,tile[0],tile[1]])
 return lines

static func raid_orders(game,from_camp=false) -> Array[Dictionary]:
 var orders: Array[Dictionary]=[]
 if game.trials.flags.treasure and game.trials.flags.chest_raids:
  for site in game.Raids.sites(game.info()):
   if game.Raids.pending(game,site) and game.Raids.state(game,site).is_empty():
    orders.append({"id":site.id,"raider":site.chest.keeper,"target":"the "+site.chest.name,"turn":game.Raids.raid_turn(game,site,from_camp)})
 for site in game.SupplyPosts.sites(game.info()):
  if game.SupplyPosts.pending(game,site):
   orders.append({"id":site.id,"raider":site.supply_post.raider,"target":site.supply_post.name,"turn":game.SupplyPosts.raid_turn(game,site,from_camp)})
 return orders

static func raider_preparations(moves: int) -> String:
 return "Raiders get up to %d %s before deployment."%[moves,"move" if moves==1 else "moves"]
