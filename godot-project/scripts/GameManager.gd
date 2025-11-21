extends Node

signal game_state_changed(new_state: Dictionary)
signal faction_reputation_changed(faction: String, reputation: int)
signal story_progress_updated(chapter: int, scene: int)

var current_chapter: int = 1
var current_scene: int = 1
var world_state: Dictionary = {}
var faction_reputations: Dictionary = {
	"Ember_Clan": 0,
	"Shadow_Brotherhood": 0,
	"Cosmic_Order": 0,
	"Forest_Guardians": 0
}
var story_flags: Dictionary = {}
var unlocked_areas: Array[String] = ["citadel_plaza"]
var completed_quests: Array[String] = []

@onready var player: Player = get_tree().get_first_node_in_group("player")
@onready var ui_manager: UIManager = $UIManager

func _ready():
	initialize_world_state()
	load_game_data()

func initialize_world_state():
	world_state = {
		"current_time": "day",
		"weather": "clear",
		"active_events": [],
		"enemy_spawns": {},
		"npc_positions": {},
		"area_states": {}
	}

func load_game_data():
	# Load saved game data if exists
	pass

func save_game_data():
	# Save current game state
	pass

func advance_story():
	current_scene += 1
	if current_scene > 5:  # 5 scenes per chapter
		current_scene = 1
		current_chapter += 1
		advance_chapter()
	
	story_progress_updated.emit(current_chapter, current_scene)
	update_world_based_on_story()

func advance_chapter():
	match current_chapter:
		2:
			unlocked_areas.append("shadow_forest")
		3:
			unlocked_areas.append("cosmic_realm")
		4:
			unlocked_areas.append("ancient_ruins")
		5:
			unlocked_areas.append("final_bastion")

func update_world_based_on_story():
	match current_chapter:
		1:
			spawn_enemies_in_area("citadel_plaza", ["ember_wraith"], 3)
		2:
			spawn_enemies_in_area("shadow_forest", ["shadow_assassin"], 5)
		3:
			spawn_enemies_in_area("cosmic_realm", ["cosmic_horror"], 4)
		_:
			# End game scenarios
			pass

func spawn_enemies_in_area(area: String, enemy_types: Array[String], count: int):
	if area not in world_state["enemy_spawns"]:
		world_state["enemy_spawns"][area] = []
	
	for i in range(count):
		var enemy_type = enemy_types[i % enemy_types.size()]
		world_state["enemy_spawns"][area].append({
			"type": enemy_type,
			"position": Vector2(randf() * 700 + 50, randf() * 300 + 200),
			"alive": true
		})

func change_faction_reputation(faction: String, amount: int):
	if faction in faction_reputations:
		faction_reputations[faction] += amount
		faction_reputation_changed.emit(faction, faction_reputations[faction])
		
		# Check for reputation milestones
		check_faction_milestones(faction)

func check_faction_milestones(faction: String):
	var reputation = faction_reputations[faction]
	
	if reputation >= 100:
		unlock_faction_rewards(faction, "ally")
	elif reputation <= -100:
		unlock_faction_rewards(faction, "enemy")

func unlock_faction_rewards(faction: String, relationship: String):
	match faction:
		"Ember_Clan":
			if relationship == "ally":
				# Unlock ember abilities
				if player:
					player.abilities_unlocked.append("ember_blessing")
		"Shadow_Brotherhood":
			if relationship == "ally":
				# Unlock stealth abilities
				if player:
					player.abilities_unlocked.append("shadow_dash")

func complete_quest(quest_id: String):
	if quest_id not in completed_quests:
		completed_quests.append(quest_id)
		# Grant rewards
		grant_quest_rewards(quest_id)

func grant_quest_rewards(quest_id: String):
	match quest_id:
		"first_blood":
			if player:
				player.gain_experience(100)
		"shadow_alliance":
			change_faction_reputation("Shadow_Brotherhood", 50)
		"cosmic_prophecy":
			advance_story()

func trigger_cinematic(cinematic_id: String):
	# Handle cinematic sequences
	match cinematic_id:
		"intro":
			play_intro_cinematic()
		"chapter_complete":
			play_chapter_complete_cinematic()
		"game_complete":
			play_ending_cinematic()

func play_intro_cinematic():
	# Show intro cinematic
	var cinematic_scene = preload("res://scenes/cinematics/IntroCinematic.tscn").instantiate()
	get_tree().current_scene.add_child(cinematic_scene)

func play_chapter_complete_cinematic():
	# Show chapter complete cinematic
	pass

func play_ending_cinematic():
	# Show ending based on player choices
	pass

func check_victory_conditions():
	# Check if player has completed main story
	if current_chapter >= 5 and current_scene >= 5:
		trigger_victory()

func trigger_victory():
	get_tree().change_scene_to_file("res://scenes/VictoryScreen.tscn")