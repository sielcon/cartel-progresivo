tool
extends AnimatedSprite


export var sprite_sheet = ""

var thread: Thread


# Called when the node enters the scene tree for the first time.
func _ready():
	if not Engine.editor_hint:
		thread = Thread.new()
		if thread.start(self, "sprite_sheet_load") != OK:
			printerr("cant create thread")
	else:
		frames = SpriteFrames.new()


func sprite_sheet_load():
	var ril = ResourceLoader.load_interactive(sprite_sheet)
	while true:
		var err = ril.poll()
		if err == ERR_FILE_EOF:
			frames = ril.get_resource()
			break
		elif err != OK:
			printerr("error loading ", sprite_sheet)
			break


func _exit_tree():
	thread.wait_to_finish()
