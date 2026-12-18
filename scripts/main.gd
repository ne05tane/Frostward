extends Node2D
@onready var score_label: Label = $HeadsUp/ScorePanel/ScoreLabel


var level: int = 1
var score: int = 0
var current_level_root: Node = null


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	current_level_root = get_node("LevelRoot")
	_load_level(level)

#Level Management :-

func _load_level(level_number: int) -> void:
	if current_level_root:
		current_level_root.queue_free()
		
	#Changing Levels
	var level_path = "res://scenes/levels/level%s.tscn" % level_number
	current_level_root = load(level_path).instantiate()
	add_child(current_level_root)
	current_level_root.name = "LevelRoot" 
	move_child(get_node("Player"), -1)
	get_node("Player").can_move = true
	_setup_level(current_level_root)
	

func _setup_level(level_root: Node) -> void:
	
	var exit = level_root.get_node_or_null("Exit")
	if exit:
		exit.body_entered.connect(_on_exit_body_entered)
	
	
	var Coin = level_root.get_node_or_null("coins")   #connect coins
	if Coin:
		for c in Coin.get_children():
			c.collected.connect(increase_score)
	
	
	var obstacles = level_root.get_node_or_null("obstacles")   #connect obstacles
	if obstacles:
		for obs in obstacles.get_children():
			obs.player_died.connect(_on_player_died)
			
#SIGNAL HANDLERS

func _on_exit_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		level += 1
		body.can_move = false
		print(level)
		call_deferred("_load_level", (level)) 
	
	
func _on_player_died(body):
	body.die()
	print("Player killed") 
	
func increase_score()-> void:
	score += 1
	score_label.text = "SCORE: %s" % score
	
	
