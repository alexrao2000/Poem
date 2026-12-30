# Difficulty playtest

Run these pairs in Poem’s temporary Debug campaign. Start each pair from the same setup and seed. Use Quick map combat if you want to make decisions without waiting for close-up playback. The normal campaign save is separate.

From the title screen, open **Options → Campaign** and switch on **Debug mode**. Then open **Open debug tools → Choose an experiment setup**. Each named setup in the table loads the map, units, rules, and seed together. To change one rule after staging a map, use **Menu → Options / audio → Campaign** and return to battle.

| Decision | Matched comparison | Record |
| --- | --- | --- |
| First fog battle | Open **A light beneath the toll chain**. Reveal Renn with Ivo’s Lantern staff, then recall and open the toll lamp with Lyra. Compare the scheduled relief and the early arrival. | Did the temporary light give enough sight to plan an attack? Was the earlier reserve worth the permanent lamp? |
| Guarded shelter | Open **The blocked charcoal shelter**. Cover Eda through the enemy phase with the guard alive, then restart the setup and attack the guard with Tarin before ending the phase. | Did you understand the occupied shelter, its healing terrain, and Eda’s deadline? How many actions would you commit to clearing the fresh Hard guard? |
| Permanent loss | Open **Last chance rescue**. Let Oren’s countdown expire, then repeat with **Permadeath** off. Finish or redeploy as the game allows. | Would you spend an action to save him under either rule? What consequence did you expect? |
| Rescue | Replay **Last chance rescue**. Rescue Oren with Lyra, wait for Ivo’s next turn, then heal Oren while Lyra carries him. Compare with allowing the countdown to expire. | What was the cost of committing Lyra’s turn? Was the countdown and recovery clear before acting? |
| Retry pressure | Open **Enemies prepare after Lyra falls**. Compare the pressure-zero and retry deployments using **View experiment report → Compare enemies**. Repeat with enemy preparation switched off. | Did the advanced raiders, enemy stats, or consumed tonics change where you deployed or which target you chose? |
| Sacrifice | Open **Sacrifice & recovery** with permadeath off. Let Oren withdraw, then use Sera to forecast the weakened Ash guard. Repeat with **Sacrifice costs & openings** off. | Was the immediate opening worth Oren’s absence and recovery cost? Would you seek the loss deliberately? |
| Windscar courier | Open **The embassy packet at dawn**. Compare the three earned approaches in **Positions**, then deploy with Silas or Bram on the packet. | Which route would you send the courier down? When would you spend the one recall, and who would you send to the lamp? |
| Section retreat | Open **Retreat with a permanent loss**. Retreat from Glass Harbor, then inspect the new war council at Kingsroad. | Which losses and rewards did you expect to carry over? Would you deliberately cause Lyra’s defeat to reset? |

For each pair, note experience with tactics games, the two choices made, the actual outcomes, and any point where the interface withheld information needed for the decision. A Debug report can preserve an exact position for a follow-up check. Keep personal details out of the report. [Debug guide](campaign-experiments.md)

## Opening release comparison

Begin a fresh Roads Between campaign on Standard, then Hard with the same Permadeath setting. On Hard, compare the main bridge approach with clearing the mill signal post before enemy phase three. Record the phases spent, rescue actions and casualties, whether the Ferry levy arrived, and whether the orchard medicine was recovered. At Greywood, compare escort progress, the actions spent clearing the sanctuary, and whether the company can still reach the eastern lamp. Choose the same rules when comparing later chapters. These new opening formations still need human balance feedback.

## Earlier automated comparison

Five matched seeds on the original 13-chapter Roads Between used the same legal planner on both sides, with carrying allowed when a patient could otherwise bleed out before reaching a healer. The nine profiles produced 45 campaign records. The figures describe the route through the Sun Engine. The 13 Common Charter chapters need their own difficulty review.

| Profile | Finished | Observed effects |
| --- | --- | --- |
| Standard recovery | 5 of 5 | No retries |
| Hard recovery | 5 of 5 | One retry |
| Hard permadeath | 4 of 5 | 17–23 permanent losses on completed runs |
| Hard permadeath with death’s door | 5 of 5 | 75 revivals, five rescues, 0–23 permanent losses |
| Hard recovery with sacrifice | 5 of 5 | 125 attacks used an active sacrifice bonus |
| Hard permadeath with legacies | 4 of 5 | 9–22 permanent losses across all five runs |
| Hard permadeath with section restarts | 4 of 5 | Two retries |
| Hard permadeath with reset preparation | 4 of 5 | Two retries |
| Hard permadeath with legacies, sections, and reset preparation | 5 of 5 | 10–21 permanent losses |

Fifteen more runs compared three Hard combinations with deliberate retreats at chapters 5 and 9. All finished. Thirty prepared deployments verified stat changes, tonic consumption, and 60 raider advances against the same deployment with pressure disabled. The recoverable profile with sacrifice recorded 15 attacks that used the bonus. These runs show what the rules and planner did. Participant observations are still required to judge perceived cost, clarity, or incentives.

```sh
GODOT_BIN=/path/to/godot python3 scripts/benchmark_experiments.py \
  --chronicle roads-between --carry-patients --output build/review/todo-balance/roads-between.json

GODOT_BIN=/path/to/godot python3 scripts/benchmark_experiments.py \
  --chronicle roads-between --carry-patients --retreat-chapter 5 --retreat-chapter 9 \
  --profile hard_permanent_all --profile hard_recoverable_all --profile hard_recoverable_pressure \
  --output build/review/todo-balance/planned-retreats.json
```
