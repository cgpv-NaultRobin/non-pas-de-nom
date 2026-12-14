extends CanvasLayer

signal finished(success)
signal pressed(hit)

var rarity_settings = {
	"common":    {"marker_speed": 400, "zone_speed": 100, "zone_width": 110, "juke_chance": 0.1},
	"uncommon":  {"marker_speed": 470, "zone_speed": 140, "zone_width": 85, "juke_chance": 0.25},
	"rare":      {"marker_speed": 540, "zone_speed": 180, "zone_width": 65, "juke_chance": 0.4},
	"legendary": {"marker_speed": 620, "zone_speed": 220, "zone_width": 50, "juke_chance": 0.6},
}

var bar = ColorRect.new()
var zone = ColorRect.new()
var marker = ColorRect.new()
var result_label = Label.new()

var speed = 0
var direction = 1
var zone_speed = 0
var zone_direction = 1
var juke_chance = 0.0
var hits = 0
var misses = 0
var playing = false

func _ready():
	bar.color = Color("#1E2A38")
	bar.position = Vector2(376, 300)
	bar.size = Vector2(400, 40)
	add_child(bar)
	zone.color = Color("#4CAF50")
	zone.size = Vector2(100, 40)
	bar.add_child(zone)
	marker.color = Color("#FFFFFF")
	marker.size = Vector2(8, 40)
	bar.add_child(marker)
	result_label.position = Vector2(0, 46)
	result_label.size = Vector2(400, 30)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.add_theme_font_size_override("font_size", 24)
	bar.add_child(result_label)
	hide()

func start(fish):
	var settings = rarity_settings[fish["rarity"]]
	speed = settings["marker_speed"]
	zone_speed = settings["zone_speed"]
	juke_chance = settings["juke_chance"]
	zone.size.x = settings["zone_width"]
	zone.position.x = randf_range(0, bar.size.x - zone.size.x)
	marker.position.x = 0
	direction = 1
	zone_direction = 1
	hits = 0
	misses = 0
	say("Press E in the green!", "#F5F5F5")
	playing = true
	show()

func say(text, color):
	result_label.text = text
	result_label.add_theme_color_override("font_color", Color(color))

func _process(delta):
	if not playing:
		return
	move_marker(delta)
	move_zone(delta)
	if Input.is_action_just_pressed("d_fish"):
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
	if middle >= zone.position.x and middle <= zone.position.x + zone.size.x:
		hits += 1
		say("Hit!", "#7CFC8A")
		pressed.emit(true)
		if randf() < juke_chance:
			zone_direction *= -1
	else:
		misses += 1
		say("Miss!", "#FF5C5C")
		pressed.emit(false)

	if hits >= 3:
		end_game(true)
	elif misses >= 3:
		end_game(false)

func end_game(success):
	playing = false
	say("Caught!" if success else "It got away!", "#F5F5F5")
	finished.emit(success)
