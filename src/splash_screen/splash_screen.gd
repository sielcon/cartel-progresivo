extends Control


export var skip_splash := false
export var main_scene: String


var ril: ResourceInteractiveLoader
var _main_scene: PackedScene


# Called when the node enters the scene tree for the first time.
func _ready():
	if not OS.is_debug_build():
		skip_splash = false

	ril = ResourceLoader.load_interactive(main_scene)
	$VideoPlayer.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if is_instance_valid(ril):
		var err = ril.poll()
		set_process(err == OK)
		if err == ERR_FILE_EOF:
			_main_scene = ril.get_resource()

			if skip_splash:
				get_tree().change_scene_to(_main_scene)



func _on_Timer_timeout():
	var t = get_tree().create_tween().set_parallel(true)
	t.tween_property($TextureRect, "modulate", Color.transparent, .24).from(Color.white)
	t.tween_property($VideoPlayer, "modulate", Color.white, .24).from(Color.transparent)
	t.chain().tween_callback($VideoPlayer, "play")

	$VideoPlayer.visible = true


func _on_VideoPlayer_finished():
	if is_instance_valid(_main_scene):
		ril.wait()
	get_tree().change_scene_to(_main_scene)
