extends "res://src/state.gd"


# Declare member variables here. Examples:
# var a = 2
# var b = "text"


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


func _transition_in(_v):
	._transition_in(_v)
	$AnimationPlayer.play("vfx")


# Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta):
#	pass
