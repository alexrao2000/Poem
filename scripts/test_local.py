#!/usr/bin/env python3
"""Run Godot suites with a deadline; script assertions can leave SceneTree alive."""
from contextlib import nullcontext
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from test_process import run_engine

ROOT = Path(__file__).resolve().parent.parent
ENGINE = os.environ.get("GODOT_BIN", "godot")
SUITES = sys.argv[1:] or ["rules", "experiments", "enemy_checkpoint", "enemy_healing", "hard_support", "crowded_rescue", "downed_map_pose", "downed_contact", "downed_cinematic", "bleedout_feedback", "trials", "charter_fieldwork", "pair_up", "guard_meter", "enemy_guard_pairs", "interpose", "formation_handoffs", "smite", "lamplight", "support_strikes", "field_engineering", "field_rain", "guard_break", "staff_arts", "staff_conditions", "field_venom", "campaign_fatigue", "supply_convoy", "field_armory", "forecast_weapons", "rally_song", "field_surrender", "field_barriers", "tide_bells", "flood_surge", "camp_skills", "stand_fast", "far_guard", "vengeance", "find_the_seam", "cavalry_charge", "measured_guard", "quick_volley", "tem_nocking", "first_draw", "second_wind", "long_sight", "family_traditions", "class_transfer", "wagon_warrant", "charter_expressions", "charter_map_actions", "charter_encounters", "battalions", "reedwing_flight", "public_readings", "field_lessons", "field_rallies", "command_range", "charter_friendships", "armored_press", "tactical_rewind", "campaign_forks", "story_outcomes", "field_parley", "mounted_retreat", "field_visibility", "local_companies", "weapon_workshop", "consecutive_strikes", "combat_arts", "spell_exertion", "heavy_weapon_recovery", "field_evacuation", "field_treasure", "chest_raids", "supply_posts", "reserve_pause", "charter_workrooms", "civilian_escort", "courier", "weapon_wear", "late_legacy", "trial_story", "permadeath", "campaign_settings", "chronicle_migration", "valley_capital", "formation_rules", "formation_ui", "debug", "debug_trace", "debug_experiments", "debug_encounters", "encounter_roster", "encounter_equipment", "encounter_battlefields", "debug_models", "debug_vanguard", "debug_caster", "debug_caster_female", "debug_caster_noor", "debug_warden", "debug_corsair", "debug_ranger", "debug_knight", "debug_rider", "movement", "action_range", "tracked_threats", "terrain", "ground_cover", "architecture", "atmosphere", "clockwork_orbit", "controls", "map_camera", "map_picking", "action_camera", "chapter_card", "phases", "visuals", "recruit_visuals", "enemy_visuals", "commanders", "commander_challenge", "revised_commanders", "commander_studies", "models", "company_art", "model_prefetch", "source_models", "model_studies", "enemy_arcanist_framing", "enemy_combat_infantry", "enemy_combat_ranged", "enemy_combat_support", "enemy_corsair_framing", "enemy_knight_framing", "enemy_knight_javelin_framing", "enemy_ranger_framing", "enemy_rider_framing", "enemy_rider_gait", "enemy_rider_javelin_framing", "enemy_studies", "enemy_preferences", "enemy_campaign", "enemy_vanguard_framing", "enemy_warden_framing", "authored_falls_arcanist", "authored_falls_corsair", "authored_falls_duelist", "authored_falls_knight", "authored_falls_ranger", "authored_falls_vanguard", "authored_falls_warden", "enemy_duelist", "enemy_duelist_framing", "skeletal_contact", "high_sword_contact", "high_axe_contact", "authored_equipment", "authored_estoc", "fall_recovery", "estoc_studies", "estoc_duelist_framing", "estoc_vanguard_framing", "estoc_enemy_duelist_framing", "estoc_enemy_vanguard_framing", "duelist_promotions", "duelist_promotion_studies", "duelist_promotion_studies_male", "sword_dancer_framing", "oathkeeper_framing", "authored_promotions", "promotion_studies", "promotion_studies_male", "standard_bearer_framing", "dawnblade_framing", "authored_grip", "authored_identity", "authored_outline", "authored_mantle", "authored_mantle_male", "mantle_clearance", "mantle_clearance_male", "authored_gaze", "javelin_gaze", "rider_javelin_gaze", "healing_gaze", "preview_gaze", "authored_cloak", "authored_caster", "authored_caster_female", "arcanist_promotions", "authored_stoles", "arcanist_promotion_studies", "arcanist_promotion_studies_vela", "arcanist_promotion_studies_noor", "arcanist_promotion_framing_male", "arcanist_promotion_framing_female", "arcanist_promotion_framing_noor", "authored_staff", "authored_staff_female", "warden_promotions", "warden_stoles", "warden_promotion_equipment_falls", "warden_promotion_previews", "warden_promotion_framing_male", "warden_promotion_framing_female", "warden_promotion_framing_galen", "luminary_healing_ivo", "luminary_healing_esme", "luminary_healing_galen", "wayfarer_healing_ivo", "wayfarer_healing_esme", "wayfarer_healing_galen", "authored_axe", "authored_axe_male", "corsair_studies", "corsair_promotions", "corsair_promotion_equipment_falls", "corsair_promotion_studies", "corsair_promotion_studies_male", "stormbreaker_framing", "trailguard_framing", "authored_bow", "authored_bow_male", "ranger_studies", "ranger_promotions", "ranger_promotion_studies", "ranger_promotion_studies_male", "ranger_promotion_framing_female", "ranger_promotion_framing_male", "ranger_promotion_framing_faye", "authored_lance", "authored_lance_male", "authored_armor", "authored_armor_male", "knight_studies", "knight_promotions", "knight_promotion_equipment_falls", "knight_promotion_studies", "knight_promotion_studies_oren", "knight_promotion_studies_rook", "knight_promotion_guards", "knight_promotion_lance_framing_female", "knight_promotion_lance_framing_male", "knight_promotion_lance_framing_rook", "knight_promotion_javelin_framing_female", "knight_promotion_javelin_framing_male", "knight_promotion_javelin_framing_rook", "authored_javelin", "authored_javelin_male", "javelin_studies", "authored_rider", "authored_rider_male", "rider_gait", "outrider_fit_una", "outrider_fit_bram", "outrider_fit_elian", "iron_lancer_fit_una", "iron_lancer_fit_bram", "iron_lancer_fit_elian", "outrider_gait", "iron_lancer_gait", "rider_promotion_studies_una", "rider_promotion_studies_bram", "rider_promotion_studies_elian", "rider_promotion_lance_framing_female", "rider_promotion_lance_framing_male", "rider_promotion_lance_framing_elian", "rider_promotion_javelin_framing_female", "rider_promotion_javelin_framing_male", "rider_promotion_javelin_framing_elian", "rider_studies", "rider_javelin_studies", "rider_lance_framing_female", "rider_lance_framing_male", "rider_javelin_framing_female", "rider_javelin_framing_male", "rider_javelin_framing_elian", "authored_hair", "authored_robe", "authored_stride", "authored_framing", "vanguard_framing", "caster_framing", "caster_framing_female", "caster_framing_noor", "staff_framing", "staff_framing_female", "staff_framing_galen", "corsair_framing", "ranger_framing_female", "ranger_framing_male", "ranger_framing_faye", "knight_framing_female", "knight_framing_male", "javelin_framing_female", "javelin_framing_male", "javelin_framing_rook", "character_head", "face_blink", "iris_palette", "cutins", "cutin_resize", "combat_camera", "combat_playback", "playback_pointer", "stage_lifecycle", "combat_motion", "slash_contact", "combat_text", "combat_trail", "locomotion", "infantry_stride", "mounted_reins", "mount_visuals", "mount_stride", "cape_motion", "hair_motion", "gaze_motion", "combat_hud", "forecast", "combat_exchange", "combat_finish", "sword_finish", "sword_reactions", "axe_bow_reactions", "caster_reactions", "knight_reactions", "rider_reactions", "staff_reaction_exchange", "axe_finish", "axe_finish_framing", "axe_finish_promotion_1_framing", "axe_finish_promotion_2_framing", "axe_finish_exchange", "lance_finish", "lance_finish_exchange", "lance_finish_framing_petra", "lance_finish_framing_oren", "lance_finish_framing_rook", "lance_finish_framing_una", "lance_finish_framing_bram", "lance_finish_framing_elian", "bow_finish", "bow_finish_exchange", "bow_finish_framing_sera", "bow_finish_framing_ari", "bow_finish_framing_faye", "sword_anticipation", "axe_anticipation", "lance_anticipation", "rider_anticipation", "bow_anticipation", "javelin_anticipation", "rider_javelin_anticipation", "javelin_anticipation_framing_petra", "javelin_anticipation_framing_oren", "javelin_anticipation_framing_rook", "javelin_anticipation_framing_una", "javelin_anticipation_framing_bram", "javelin_anticipation_framing_elian", "javelin_anticipation_exchange", "rider_javelin_anticipation_exchange", "preview_javelin_actions", "spell_finish", "spell_finish_exchange", "spell_finish_framing_tarin", "spell_finish_framing_vela", "spell_finish_framing_noor", "spell_anticipation", "spell_anticipation_framing_tarin", "spell_anticipation_framing_vela", "spell_anticipation_framing_noor", "spell_anticipation_exchange", "spell_anticipation_exchange_male", "preview_caster_actions", "bow_draw_continuity", "bow_anticipation_framing_sera", "bow_anticipation_framing_ari", "bow_anticipation_framing_faye", "bow_anticipation_exchange", "bow_anticipation_exchange_male", "preview_ranger_actions", "lance_anticipation_framing_petra", "lance_anticipation_framing_oren", "lance_anticipation_framing_rook", "lance_anticipation_framing_una", "lance_anticipation_framing_bram", "lance_anticipation_framing_elian", "knight_anticipation_exchange", "rider_anticipation_exchange", "preview_knight_actions", "preview_rider_actions", "axe_anticipation_exchange", "axe_anticipation_framing", "axe_anticipation_promotion_1_framing", "axe_anticipation_promotion_2_framing", "sword_anticipation_framing", "sword_anticipation_promotion_1_framing", "sword_anticipation_promotion_2_framing", "sword_finish_framing", "sword_finish_promotion_1_framing", "sword_finish_promotion_2_framing", "sword_finish_exchange", "sword_approach", "combat_defeat", "casualty", "map_exchange", "map_projectiles", "spell_charge", "spell_burst", "spellbook", "healing", "healing_revised", "revival_feedback", "revival_poses", "revival_preview", "rig_batching", "batching", "equipment", "equipment_balance", "equipment_visuals", "enemy_loadouts", "combat_stats", "promotions", "promotion_weapons", "promotion_weapon_models", "training_seals", "camp_experience", "camp_sparring", "costumes", "preview_camera", "preview_models", "preview_special_actions", "preview_axe_actions", "supports", "progress", "variable_growth", "bond_reward", "transfer", "saves", "tactics", "campaign", "campaign_route", "campaign_editor", "objectives", "commander_standard", "presentation", "story", "dialogue_expressions", "debug_dialogue", "story_survivors", "audio", "music_room", "ui_audio", "travel_audio", "field_audio", "preferences", "model_preferences", "menus", "company", "title_backdrop", "dialogue_backdrop", "lantern_quay", "lowwater_camp", "bent_mile_road", "kingsroad_quay", "reed_south_approach", "greywood_wheel", "glass_harbor_outer_pier", "hallow_granary_screen", "windscar_packet", "cinderford_orchard", "aqueduct_cistern", "starfall_bell", "reddeep_quench", "crown_service_moat", "sun_ring_drainage", "lowwater_levee", "needle_tailrace", "kiln_ash_yard", "lantern_outer_berths", "measures_south_court", "pale_settling_basin", "beacon_charcoal_road", "scribe_ferry_annex", "mill_south_race", "steps_registry_lane", "archive_plate_vault", "unlocked_mill", "chapter_lighting", "storybook", "paper_runner", "ally_reserves", "local_watch", "commander_withdrawal", "tally_pen"]
logs = ROOT / "build/logs"
logs.mkdir(parents=True, exist_ok=True)
for name in SUITES:
    if name == "saves":
        subprocess.run(["node", str(ROOT / "tests/test_browser_journal.cjs")], check=True)
    if name == "campaign_editor":
        subprocess.run(["node", str(ROOT / "tests/test_web_campaign_files.cjs")], check=True)
    script = ROOT / f"tests/test_{name}.gd"
    if not script.is_file():
        raise SystemExit(f"Unknown suite: {name}")
    project_path = Path(tempfile.gettempdir()) if name == "export" else ROOT
    command = [ENGINE, "--headless", "--log-file", str(logs / f"{name}.log"),
               "--path", str(project_path), "--script", str(script)]
    if name == "infantry_stride":
        # 61 Hz exposes the last partially blended frame of the 200 ms entry.
        command.extend(["--fixed-fps", "61"])
    elif name == "mount_stride":
        # Sample several fully blended steps during the short mounted approach.
        command.extend(["--fixed-fps", "120"])
    elif name == "downed_cinematic":
        # Sample the fall and return at display intervals without waiting for nine full exchanges.
        command.extend(["--fixed-fps", "60"])
    elif name in {"campaign_editor", "campaign_settings", "staff_arts", "commander_challenge", "encounter_equipment", "debug_experiments", "sword_approach"}:
        # Advance menus and map effects without waiting for display time.
        command.extend(["--fixed-fps", "60"])
    if name == "export":
        command.extend(["--main-pack", str(ROOT / "build/web/index.pck")])
    # The model preference suite plays 24 full 3D exchanges at normal speed.
    # The enemy support suite plays recovery with every staff and several Rider exchanges at normal speed.
    # Campaign settings opens a fresh deployment for each switch with permadeath on and off.
    # The Charter suite plays full exchanges for ordinary and critical reactions per promotion.
    # Revival adds dense outfit samples and plays thirteen recovery flows plus both Charter recipients.
    # The equipment suite exercises every compatible item in two seeded catalogs
    # before playing twelve model encounters and checking three viewport sizes.
    # The exported-package suite also plays combat at normal speed.
    timeout = {"campaign_editor": 150, "campaign_settings": 300, "debug_experiments": 180, "model_preferences": 180,
               "enemy_combat_support": 180, "staff_arts": 180, "charter_encounters": 420,
               "encounter_equipment": 240, "revival_poses": 150, "revival_feedback": 120, "export": 150}.get(name, 90)
    scratch_key, scratch_prefix = {
        "ally_reserves": ("POEM_ALLY_RESERVES_TEST_WORKSPACE", "poem-ally-reserves-test-"),
        "archive_plate_vault": ("POEM_ARCHIVE_TEST_WORKSPACE", "poem-archive-test-"),
        "bent_mile_road": ("POEM_BENT_MILE_TEST_WORKSPACE", "poem-bent-mile-test-"),
        "campaign_editor": ("POEM_EDITOR_TEST_WORKSPACE", "poem-editor-test-"),
        "chronicle_migration": ("POEM_CHRONICLE_TEST_WORKSPACE", "poem-chronicle-test-"),
        "storybook": ("POEM_STORYBOOK_TEST_WORKSPACE", "poem-storybook-test-"),
        "commander_withdrawal": ("POEM_WITHDRAWAL_TEST_WORKSPACE", "poem-withdrawal-test-"),
        "combat_arts": ("POEM_COMBAT_ARTS_TEST_WORKSPACE", "poem-combat-arts-test-"),
        "controls": ("POEM_CONTROLS_TEST_WORKSPACE", "poem-controls-test-"),
        "debug": ("POEM_DEBUG_TEST_WORKSPACE", "poem-debug-test-"),
        "downed_cinematic": ("POEM_DOWNED_TEST_WORKSPACE", "poem-downed-test-"),
        "export": ("POEM_EXPORT_TEST_WORKSPACE", "poem-export-test-"),
        "far_guard": ("POEM_FAR_GUARD_TEST_WORKSPACE", "poem-far-guard-test-"),
        "field_surrender": ("POEM_SURRENDER_TEST_WORKSPACE", "poem-surrender-test-"),
        "hard_support": ("POEM_HARD_SUPPORT_TEST_WORKSPACE", "poem-hard-support-test-"),
        "forecast": ("POEM_FORECAST_TEST_WORKSPACE", "poem-forecast-test-"),
        "formation_ui": ("POEM_FORMATION_TEST_WORKSPACE", "poem-formation-test-"),
        "map_camera": ("POEM_CAMERA_TEST_WORKSPACE", "poem-camera-test-"),
        "mounted_retreat": ("POEM_RETREAT_TEST_WORKSPACE", "poem-retreat-test-"),
        "paper_runner": ("POEM_PAPER_RUNNER_TEST_WORKSPACE", "poem-paper-runner-test-"),
        "preview_models": ("POEM_MODEL_PREVIEW_TEST_WORKSPACE", "poem-model-preview-test-"),
        "promotions": ("POEM_PROMOTION_TEST_WORKSPACE", "poem-promotion-test-"),
        "reedwing_flight": ("POEM_FLIGHT_TEST_WORKSPACE", "poem-reedwing-test-"),
        "staff_arts": ("POEM_STAFF_TEST_WORKSPACE", "poem-staff-arts-test-"),
        "staff_conditions": ("POEM_STAFF_TEST_WORKSPACE", "poem-staff-conditions-test-"),
        "story_outcomes": ("POEM_OUTCOMES_TEST_WORKSPACE", "poem-outcomes-test-"),
        "supply_posts": ("POEM_SUPPLY_TEST_WORKSPACE", "poem-supply-posts-test-"),
        "supply_convoy": ("POEM_CONVOY_TEST_WORKSPACE", "poem-convoy-test-"),
        "sword_approach": ("POEM_SWORD_APPROACH_WORKSPACE", "poem-sword-approach-test-"),
        "tactical_rewind": ("POEM_RECALL_TEST_WORKSPACE", "poem-recall-test-"),
        "tide_bells": ("POEM_SIEGE_TEST_WORKSPACE", "poem-siege-test-"),
        "tracked_threats": ("POEM_TRACKING_TEST_WORKSPACE", "poem-tracking-test-"),
    }.get(name, (None, None))
    scratch_context = tempfile.TemporaryDirectory(prefix=scratch_prefix) if scratch_key else nullcontext()
    try:
        with scratch_context as scratch:
            environment = {**os.environ, scratch_key: scratch} if scratch else None
            result = run_engine(command, cwd=ROOT, timeout=timeout, env=environment)
    except subprocess.TimeoutExpired as error:
        output = error.stdout or b""
        if isinstance(output, bytes):
            output = output.decode(errors="replace")
        (logs / f"{name}-output.log").write_text(output)
        print(output)
        raise SystemExit(f"FAIL: {name} exceeded {timeout} seconds (possible script assertion)")
    (logs / f"{name}-output.log").write_text(result.stdout)
    print(result.stdout, end="", flush=True)
    engine_errors = [line for line in result.stdout.splitlines()
                     if line.startswith("ERROR:") and 'Condition "ret != noErr"' not in line]
    if result.returncode or engine_errors or "SCRIPT ERROR:" in result.stdout or "PASS" not in result.stdout:
        raise SystemExit(f"FAIL: {name} did not finish successfully")
print(f"PASS: {len(SUITES)} suites completed")
