extends Control


signal entered
signal exited


export (bool) var transition_in setget _transition_in
export (bool) var transition_out setget _transition_out


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


func _transition_in(_v):
	emit_signal("entered")


func _transition_out(_v):
	emit_signal("exited")
