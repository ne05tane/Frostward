extends Node2D
@onready var score_label: Label = $HeadsUp/ScorePanel/ScoreLabel

var score: int = 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_setup_level()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _setup_level() -> void:
	var Coin = $LevelRoot.get_node_or_null("coins")   #connect coins
	if Coin:
		for c in Coin.get_children():
			c.collected.connect(increase_score)
	
	
	
	var obstacles = $LevelRoot.get_node_or_null("obstacles")   #connect obstacles
	if obstacles:
		for obs in obstacles.get_children():
			obs.player_died.connect(_on_player_died)
			
#SIGNAL HANDLERS
func _on_player_died(body):
	body.die()
	print("Player killed") 
	
func increase_score()-> void:
	score += 1
	score_label.text = "SCORE: %s" % score
	
	
