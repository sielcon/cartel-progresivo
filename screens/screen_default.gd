extends "res://src/state.gd"


func _transition_in(_v):
	._transition_in(_v)
	$AnimationPlayer.play("vfx")
