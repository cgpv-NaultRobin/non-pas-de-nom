extends Node2D

enum State {IDLE, CASTING, WAITING, BITE, MINIGAME, RESULT}

@onready var rod = $Rod
@onready var wait_timer = $WaitTimer
@onready var bite_timer = $BiteTimer
@onready var message = $CanvasLayer/Message
@onready var minigame = $CanvasLayer/FeeshMinigame
@onready var bite_mark = $CanvasLayer/BiteMark
@onready var fish_icon = $CanvasLayer/FishIcon

var state = State.IDLE
var current_fish

var fish_list = [
	{"name": "Sardine", "weight": 100, "rarity": "common", "min_kg": 0.05, "max_kg": 0.2, "icon": preload("res://fishing/fish/fish_sardine.png")},
	{"name": "Anchois", "weight": 100, "rarity": "common", "min_kg": 0.01, "max_kg": 0.05, "icon": preload("res://fishing/fish/fish_anchois.png")},
	{"name": "Perche", "weight": 100, "rarity": "common", "min_kg": 0.2, "max_kg": 1.5, "icon": preload("res://fishing/fish/fish_perche.png")},
	{"name": "Carpe", "weight": 100, "rarity": "common", "min_kg": 2.0, "max_kg": 15.0, "icon": preload("res://fishing/fish/fish_carpe.png")},
	{"name": "Achigan", "weight": 30, "rarity": "uncommon", "min_kg": 0.5, "max_kg": 4.0, "icon": preload("res://fishing/fish/fish_achigan.png")},
	{"name": "Truite", "weight": 30, "rarity": "uncommon", "min_kg": 0.5, "max_kg": 5.0, "icon": preload("res://fishing/fish/fish_truite.png")},
	{"name": "Poisson-chat", "weight": 30, "rarity": "uncommon", "min_kg": 1.0, "max_kg": 20.0, "icon": preload("res://fishing/fish/fish_poisson_chat.png")},
	{"name": "Saumon", "weight": 5, "rarity": "rare", "min_kg": 2.0, "max_kg": 15.0, "icon": preload("res://fishing/fish/fish_saumon.png")},
	{"name": "Espadon", "weight": 5, "rarity": "rare", "min_kg": 50.0, "max_kg": 300.0, "icon": preload("res://fishing/fish/fish_espadon.png")},
	{"name": "Carpe dorée", "weight": 1, "rarity": "legendary", "min_kg": 1.0, "max_kg": 8.0, "icon": preload("res://fishing/fish/fish_carpe_doree.png")},
]


# Called when the node enters the scene tree for the first time.
func _ready():
	wait_timer.one_shot = true
	bite_timer.one_shot = true
	wait_timer.timeout.connect(on_fish_bite)
	bite_timer.timeout.connect(on_bite_missed)
	rod.animation_finished.connect(on_rod_finished)
	minigame.finished.connect(on_minigame_finished)
	minigame.hide()
	message.hide()
	rod.play("idle")
	bite_mark.text = "!!!"
	bite_mark.add_theme_font_size_override("font_size", 72)
	bite_mark.add_theme_color_override("font_color", Color("#FF2D2D"))
	bite_mark.add_theme_color_override("font_outline_color", Color("#FFFFFF"))
	bite_mark.add_theme_constant_override("outline_size", 12)
	fish_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fish_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fish_icon.size = Vector2(128, 128)
	fish_icon.hide()
	bite_mark.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if not Input.is_action_just_pressed("reel"):
		return
		
	if state == State.IDLE:
		state = State.CASTING
		rod.play("cast")
	elif state == State.WAITING:
		wait_timer.stop()
		end_fishing("On scalme la vitesse lala")
	elif state == State.BITE:
		bite_timer.stop()
		start_minigame()
		
func on_rod_finished():
	if state == State.CASTING:
		state = State.WAITING
		wait_timer.start(randf_range(2.0, 6.0))
		
func on_fish_bite():
	state = State.BITE
	current_fish = pick_fish()
	show_bite_mark()
	bite_timer.start()
	
func show_bite_mark():
	# The bobber lands 62 right and 10 down from the rod's position
	var bobber = rod.get_global_transform_with_canvas() * Vector2(62, 10)
	bite_mark.reset_size()
	bite_mark.position = bobber - Vector2(bite_mark.size.x / 2, bite_mark.size.y + 10)
	bite_mark.show()
	
func on_bite_missed():
	end_fishing("Trop lent gros bum.")
	
func start_minigame():
	state = State.MINIGAME
	message.hide()
	minigame.show()
	bite_mark.hide()
	# Deferred, so the press that hooked the fish isn't counted again
	minigame.start.call_deferred(current_fish)
	
func on_minigame_finished(success):
	if not success:
		end_fishing("It got away!")
		return

	# Squaring the roll makes big ones less common
	var kg = lerpf(current_fish["min_kg"], current_fish["max_kg"], pow(randf(), 2))
	var size_text = "%.1f kg" % kg
	if kg < 1.0:
		size_text = "%d g" % roundi(kg * 1000)

	end_fishing("You caught: " + current_fish["name"] + " (" + size_text + ")")
	show_fish()

func show_fish():
	fish_icon.texture = current_fish["icon"]
	message.reset_size()
	var center_x = message.position.x + message.size.x / 2
	fish_icon.position = Vector2(center_x - 64, message.position.y - 136)
	fish_icon.show()
	
func end_fishing(text):
	state = State.RESULT
	message.text = text
	message.show()
	rod.play("reel")
	await get_tree().create_timer(1.5).timeout
	message.hide()
	fish_icon.hide()
	minigame.hide()
	bite_mark.hide()
	rod.play("idle")
	state = State.IDLE

func pick_fish():
	#Total de weight
	var total = 0
	for fish in fish_list:
		total += fish["weight"]
	
	#Random entre 0 et total ci-dessus
	var roll = randf() * total

	#3 Soustrait weight au roll
	for fish in fish_list:
		roll -= fish["weight"]
		if roll <= 0:
			return fish

	return fish_list.back()
		
