extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_level()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _setup_level() -> void:
	var obstacles = $LevelRoot.get_node_or_null("obstacles")   #connect obstacles
	if obstacles:
		for obs in obstacles.get_children():
			obs.player_died.connect(_on_player_died)
			
#SIGNAL HANDLERS
func _on_player_died(body):
	print(body)
	print("Player killed") 
	
