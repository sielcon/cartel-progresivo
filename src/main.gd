extends Control


const states = [
	"res://screens/screen1.tscn",
	"res://screens/screen2.tscn",
	"res://screens/screen3.tscn",
	"res://screens/screen4.tscn",
	"res://screens/screen5.tscn",
]


export var next := 0


var thread: Thread
var current: Node
var old: Node
var next_scene: PackedScene


# Called when the node enters the scene tree for the first time.
func _ready():
#	var cmdline_args = get_cmdline_arguments()
	if not Engine.editor_hint:
		# fix async connectivity issues
		if Broker.is_connected_to_broker():
			_on_broker_connected(0)
			_on_broker_data_updated()
		else:
			Broker.connect("connected", self, "_on_broker_connected")

		Broker.connect("data_updated", self, "_on_broker_data_updated")
		VisualServer.set_default_clear_color(Color.black)
		$Timer.wait_time = Config.SCREEN_TIMEOUT
		load_next_scene()


func _input(event):
	if not Engine.editor_hint:
		if event is InputEventKey and event.pressed:
			if event.scancode == KEY_ESCAPE:
				get_tree().quit(0)


func load_next_scene():
	thread = Thread.new()
	if thread.start(self, "scene_load", states[next]) != OK:
		printerr("cant create thread")


func scene_load(path):
	$LoadingSpinner.raise()
	var ril = ResourceLoader.load_interactive(path)
	while true:
		var err = ril.poll()
		if err == ERR_FILE_EOF:
			next_scene = ril.get_resource()
			break
		elif err != OK:
			printerr("error loading ", path)
			break
	call_deferred("enter_state")


func enter_state():
	# Always wait for threads to finish, this is required on Windows.
	if thread and thread.is_active():
		thread.wait_to_finish()

	current = next_scene.instance()
	add_child(current)
	if is_instance_valid(old):
		old.raise()

	# Transition new and old screens simultaneusly
	current.call_deferred("_transition_in", true)
	if is_instance_valid(old):
		old.call_deferred("_transition_out", true)
		yield(old, "exited")
		old.call_deferred("queue_free")

	$Timer.start()


func exit_state():
	if next != null and states.size() > next:
		if is_instance_valid(thread) and thread.is_alive():
			thread.wait_to_finish()
		old = current
		load_next_scene()


func switch_state(state):
	if next != state:
		next = state
		exit_state()


func get_cmdline_arguments() -> Dictionary:
	var arguments = {}
	for argument in OS.get_cmdline_args():
		if argument.find("=") > -1:
			var key_value = argument.split("=")
			arguments[key_value[0].lstrip("--")] = key_value[1]
		else:
			# Options without an argument will be present in the dictionary,
			# with the value set to an empty string.
			arguments[argument.lstrip("--")] = ""

	return arguments


func _on_broker_connected(_reason_code):
	pass


func _on_broker_data_updated():
	pass


func _on_Timer_timeout():
	switch_state((next + 1) % states.size())
