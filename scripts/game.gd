extends Node2D

@onready var score_label: Label = $HeadsUp/ScorePanel/ScoreLabel
@onready var player: Node2D = $Player
@onready var menu = $Menu
@export var start_position: Vector2 = Vector2.ZERO

var level: int = 1
var score: int = 0
var portal_sprite: AnimatedSprite2D = null
var current_level_root: Node = null
var loading_level: bool = false


func _ready() -> void:
	current_level_root = get_node_or_null("LevelRoot")
	_load_level.call_deferred(level)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_menu()

func _toggle_menu() -> void:
	if menu.visible:
		_close_menu()
	else:
		_open_menu()

func _open_menu() -> void:
	menu.show()
	player.can_move = false
	
func _close_menu() -> void:
	menu.hide()
	player.can_move = true
	
func _load_level(level_number: int) -> void:
	loading_level = true

	if current_level_root:
		current_level_root.queue_free()

	var level_path := "res://scenes/levels/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	current_level_root.name = "LevelRoot"
	add_child(current_level_root)

	_move_player_to_start(current_level_root)
	move_child(player, -1)

	player.can_move = true
	_setup_level(current_level_root)

	await get_tree().physics_frame
	loading_level = false


func _move_player_to_start(level_root: Node) -> void:
	var start_node := level_root.get_node_or_null("SpawnPoint")
	if start_node == null:
		start_node = level_root.get_node_or_null("StartPoint")

	if start_node is Node2D:
		player.global_position = start_node.global_position
	else:
		player.global_position = start_position

	if "velocity" in player:
		player.velocity = Vector2.ZERO


func _setup_level(level_root: Node) -> void:
	
	var exit := level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)
		exit.monitoring = false
		portal_sprite = exit.get_node_or_null("Portal")
		print("portal_sprite:", portal_sprite)
		if portal_sprite:
			portal_sprite.visible = false

	var candies := level_root.get_node_or_null("candy_cane")
	if candies:
		for c in candies.get_children():
			c.collected.connect(increase_score)

	var obstacles := level_root.get_node_or_null("obstacles")
	if obstacles:
		for obs in obstacles.get_children():
			obs.player_died.connect(_on_player_died)
	
	var carrot := level_root.get_node_or_null("key/Carrot")
	print("carrot", carrot)
	if carrot:
		carrot.collected.connect(_on_carrot_collected)
	
	
func _on_carrot_collected() -> void:
	if portal_sprite: 
		portal_sprite.visible = true
	var exit := current_level_root.get_node_or_null("Exit")
	if exit:
		exit.monitoring = true
			
	


func _on_exit_body_entered(body: Node2D) -> void:
	if loading_level:
		return
	if body.name == "Player":
		loading_level = true
		level = 2
		player.can_move = false
		_load_level.call_deferred(level)


func _on_player_died(body: Node = null) -> void:
	if body and body.has_method("die"):
		body.die()
	elif player.has_method("die"):
		player.die()
	_open_menu()


func increase_score() -> void:
	score += 1
	score_label.text = "SCORE: %s" % score


func _on_restart_pressed() -> void:
	_close_menu()
	level = 1
	score = 0
	score_label.text = "SCORE:0"
	player.alive = true
	player.can_move = true
	player.velocity = Vector2.ZERO
	_load_level.call_deferred(level)


func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_continue_pressed() -> void:
	_close_menu()
