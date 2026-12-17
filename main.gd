extends Node

const icicles_scene = preload("res://icicles.tscn")
const ornament_scene = preload("res://ornament.tscn")
const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0
const ORNAMENT = 3

var next_icicle_x = 900.0
var icicle_list = []
var ornament_list: Array = []
var score = 0
var game_over = false
var can_restart = false

@onready var player = $player
@onready var borders = $borders
@onready var score_label = $ui/scorelabel
@onready var message_label = $ui/messagelabel

func _ready() -> void: 
	player.died.connect(_on_player_died)

func _process(delta: float) -> void:
	borders.position.x = player.position.x
	if player.started and not game_over:
		message_label.hide()
	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		if randf() < 0.6:
			spawn_ornament(next_icicle_x + SPACING * 0.5)
		next_icicle_x += SPACING
	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()
	if ornament_list.size() > 0:
		if not is_instance_valid(ornament_list[0]):
			ornament_list.pop_front()
		elif ornament_list[0].position.x < player.position.x - 1000.0:
			ornament_list.pop_front().queue_free()
	if can_restart and Input.is_action_just_pressed("jump"):
		get_tree().reload_current_scene()

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored)
	add_child(icicles)
	icicle_list.append(icicles)

func spawn_ornament(x: float) -> void:
	var ornament = ornament_scene.instantiate()
	var risky_y = GAP_Y_MIN - 40.0 if randf() < 0.5 else GAP_Y_MAX + 40.0
	ornament.position = Vector2(x, risky_y)
	ornament.collected.connect(_on_ornament_collected)
	add_child(ornament)
	ornament_list.append(ornament)

func _on_scored() -> void:
	score += 1
	score_label.text = str(score)

func _on_ornament_collected() -> void:
	score += ORNAMENT
	score_label.text = str(score)

func _on_player_died() -> void:
	game_over = true
	message_label.text = "you were not jolly enough :(\nyou got " + str(score) + " points\nclick to try again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	can_restart = true
