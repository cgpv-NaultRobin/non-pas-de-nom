extends Control

signal finished(success)

@onready var bar = $Bar
@onready var zone = $Bar/Zone
@onready var marker = $Bar/Marker
@onready var result_label = $ResultLabel

var rarity_settings = { 
	"common":    {"marker_speed": 400, "zone_speed": 100, "zone_width": 110, "juke_chance": 0.1},
	"uncommon":  {"marker_speed": 470, "zone_speed": 140, "zone_width": 85, "juke_chance": 0.25},
	"rare":      {"marker_speed": 540, "zone_speed": 180, "zone_width": 65, "juke_chance": 0.4},
	"legendary": {"marker_speed": 620, "zone_speed": 220, "zone_width": 50, "juke_chance": 0.6},
}

var juke_chance = 0.0
var speed = 0
var direction = 1
var zone_speed = 0
var zone_direction = 1
var hits = 0
var misses = 0
var playing = false

# Temporary, for testing with F6
#func _ready():
#	start({"rarity": "common"})

func start(fish):
	var settings = rarity_settings[fish["rarity"]]
	juke_chance = settings["juke_chance"]
	speed = settings["marker_speed"]
	zone_speed = settings["zone_speed"]
	zone.size.x = settings["zone_width"]
	zone.position.x = randf_range(0, bar.size.x - zone.size.x)
	marker.position.x = 0
	direction = 1
	zone_direction = 1	
	hits = 0
	misses = 0
	result_label.text = ""
	playing = true

func _process(delta):
	if not playing:
		return
	move_marker(delta)
	move_zone(delta)
	if Input.is_action_just_pressed("reel"):
		check_press()

func move_marker(delta):
	marker.position.x += speed * direction * delta
	var limit = bar.size.x - marker.size.x

	if marker.position.x >= limit:
		marker.position.x = limit
		direction = -1
	elif marker.position.x <= 0:
		marker.position.x = 0
		direction = 1

func move_zone(delta):
	zone.position.x += zone_speed * zone_direction * delta
	var limit = bar.size.x - zone.size.x

	if zone.position.x >= limit:
		zone.position.x = limit
		zone_direction = -1
	elif zone.position.x <= 0:
		zone.position.x = 0
		zone_direction = 1

func check_press():
	var middle = marker.position.x + marker.size.x / 2
	var left = zone.position.x
	var right = zone.position.x + zone.size.x

	if middle >= left and middle <= right:
		hits += 1
		result_label.text = "Hit!"
		if randf() <= juke_chance:
			zone_direction *= -1
	else:
		misses += 1
		result_label.text = "Miss!"

	if hits >= 3:
		end_game(true)
	elif misses >= 3:
		end_game(false)

func end_game(success):
	playing = false
	result_label.text = "Caught!" if success else "It got away!"
	finished.emit(success)
