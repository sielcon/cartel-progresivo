extends "res://addons/GDPaho/PahoClient.gd"


signal data_updated

const MQTT_QOS = 0
onready var MQTT_TOPIC = "sts/%s/s/%s/#" % [Config.APP_ID, Config.APP_CLIENT_ID]

var _mqtt_data:= []
var data: Dictionary


# Called when the node enters the scene tree for the first time.
func _ready():
	printt("Device id", Config.APP_CLIENT_ID)

	if Config.HOST != null and Config.PORT != null:
		connect("connected", self, "_on_PahoClient_connected")
		connect("received", self, "_on_PahoClient_received")

		broker_protocol = Config.PROTOCOL
		broker_address = Config.HOST
		broker_port = Config.PORT
		username = Config.USERNAME
		password = Config.PASSWORD

		initialize()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if not _mqtt_data.empty():
		for d in _mqtt_data:
			data.merge(d.values()[0], true)
		_mqtt_data.clear()
		emit_signal("data_updated")


func _on_PahoClient_received(topic, payload):
	if payload.empty():
		return

	var json = JSON.parse(payload)
	if json.error == OK:
		_mqtt_data.push_back({topic: json.result})


func _on_PahoClient_connected(_reason_code):
	print("Connected to the broker!")
	subscribe(MQTT_TOPIC, MQTT_QOS)

	var healthcheck = Timer.new()
	add_child(healthcheck)
	healthcheck.connect("timeout", self, "_healthcheck_timeout")
	healthcheck.wait_time = Config.HEALTH_TIMEOUT
	healthcheck.one_shot = false
	healthcheck.start()
	_healthcheck_timeout()


func _healthcheck_timeout():
	publish("sts/%s/c/%s/alive" % [Config.APP_ID, Config.APP_CLIENT_ID], \
		JSON.print({
			"status": "OK",
			"ts": OS.get_system_time_msecs(),
		}))
