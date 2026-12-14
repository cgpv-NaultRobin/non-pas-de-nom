extends Node2D

enum State {IDLE, CASTING, WAITING, BITE, MINIGAME, RESULT}

var state = State.IDLE
var current_fish
var player
var bucket
var water

var rod = AnimatedSprite2D.new()
var wait_timer = Timer.new()
var bite_timer = Timer.new()
var minigame = preload("res://desert/scripts/minigame.gd").new()

var ui = CanvasLayer.new()
var message = Label.new()
var prompt = Label.new()
var bite_mark = Label.new()
var fish_icon = TextureRect.new()

var fish_list = [
	{"name": "Sardine", "weight": 100, "rarity": "common", "min_kg": 0.05, "max_kg": 0.2, "icon": preload("res://desert/art/fish/fish_sardine.png")},
	{"name": "Anchois", "weight": 100, "rarity": "common", "min_kg": 0.01, "max_kg": 0.05, "icon": preload("res://desert/art/fish/fish_anchois.png")},
	{"name": "Perche", "weight": 100, "rarity": "common", "min_kg": 0.2, "max_kg": 1.5, "icon": preload("res://desert/art/fish/fish_perche.png")},
	{"name": "Carpe", "weight": 100, "rarity": "common", "min_kg": 2.0, "max_kg": 15.0, "icon": preload("res://desert/art/fish/fish_carpe.png")},
	{"name": "Achigan", "weight": 30, "rarity": "uncommon", "min_kg": 0.5, "max_kg": 4.0, "icon": preload("res://desert/art/fish/fish_achigan.png")},
	{"name": "Truite", "weight": 30, "rarity": "uncommon", "min_kg": 0.5, "max_kg": 5.0, "icon": preload("res://desert/art/fish/fish_truite.png")},
	{"name": "Poisson-chat", "weight": 30, "rarity": "uncommon", "min_kg": 1.0, "max_kg": 20.0, "icon": preload("res://desert/art/fish/fish_poisson_chat.png")},
	{"name": "Saumon", "weight": 5, "rarity": "rare", "min_kg": 2.0, "max_kg": 15.0, "icon": preload("res://desert/art/fish/fish_saumon.png")},
	{"name": "Espadon", "weight": 5, "rarity": "rare", "min_kg": 50.0, "max_kg": 300.0, "icon": preload("res://desert/art/fish/fish_espadon.png")},
	{"name": "Carpe dorée", "weight": 1, "rarity": "legendary", "min_kg": 1.0, "max_kg": 8.0, "icon": preload("res://desert/art/fish/fish_carpe_doree.png")},
]

func _ready():
	rod.offset = Vector2(26, -14)
	add_child(rod)
	rod.animation_finished.connect(on_rod_finished)
	rod.frame_changed.connect(on_rod_frame)
	minigame.pressed.connect(on_minigame_press)

	wait_timer.one_shot = true
	bite_timer.one_shot = true
	bite_timer.wait_time = 0.8
	add_child(wait_timer)
	add_child(bite_timer)
	wait_timer.timeout.connect(on_fish_bite)
	bite_timer.timeout.connect(on_bite_missed)

	add_child(ui)
	add_child(minigame)
	minigame.finished.connect(on_minigame_finished)

	setup_label(message, 32, Color("#FFFFFF"))
	message.position = Vector2(0, 220)
	message.size = Vector2(1152, 44)
	setup_label(prompt, 24, Color("#FFF6D4"))
	prompt.position = Vector2(0, 600)
	prompt.size = Vector2(1152, 32)
	setup_label(bite_mark, 72, Color("#FF2D2D"))
	bite_mark.text = "!!!"
	bite_mark.hide()

	fish_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fish_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fish_icon.position = Vector2(512, 80)
	fish_icon.size = Vector2(128, 128)
	fish_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fish_icon.hide()
	ui.add_child(fish_icon)

	bucket.total_species = fish_list.size()
	bucket.refresh()

func setup_label(label, font_size, color):
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color("#2A2326"))
	label.add_theme_constant_override("outline_size", 8)
	ui.add_child(label)

func near_rod():
	return abs(player.position.x - 200.0) < 22.0 and player.is_on_floor()

func _process(_delta):
	# The rod and bobber jerk around while the fish fights
	rod.position = Vector2.ZERO
	if state == State.MINIGAME:
		rod.position = Vector2(randi_range(-1, 1), randi_range(-1, 1))

	prompt.text = ""
	if state == State.IDLE and near_rod():
		prompt.text = "Press E to fish"
	elif state == State.WAITING:
		prompt.text = "Wait for !!! then press E"

	if not Input.is_action_just_pressed("d_fish"):
		return

	if state == State.IDLE and near_rod():
		state = State.CASTING
		player.busy = true
		player.position.x = 196.0
		rod.play("cast")
	elif state == State.WAITING:
		wait_timer.stop()
		end_fishing("Too early!")
	elif state == State.BITE:
		bite_timer.stop()
		start_minigame()

func on_rod_frame():
	# Frame 7 of the cast is where the bobber hits the water
	if state == State.CASTING and rod.animation == "cast" and rod.frame == 7:
		water.splash(water.BOBBER, 1.2)

func on_minigame_press(hit):
	water.splash(water.BOBBER, 1.5 if hit else 0.6)

func on_rod_finished():
	if state == State.CASTING:
		state = State.WAITING
		wait_timer.start(randf_range(2.0, 6.0))

func on_fish_bite():
	state = State.BITE
	current_fish = pick_fish()
	var bobber = get_global_transform_with_canvas() * Vector2(62, 10)
	bite_mark.reset_size()
	bite_mark.position = bobber - Vector2(bite_mark.size.x / 2, bite_mark.size.y + 10)
	bite_mark.show()
	bite_timer.start()
	water.splash(water.BOBBER, 0.8)
	water.target_rough = 0.45

func on_bite_missed():
	end_fishing("Too slow!")

func start_minigame():
	state = State.MINIGAME
	water.target_rough = 1.0
	bite_mark.hide()
	# Deferred, so the press that hooked the fish isn't counted again
	minigame.start.call_deferred(current_fish)

func on_minigame_finished(success):
	if success:
		land_fish()
	else:
		end_fishing("It got away!")

func land_fish():
	state = State.RESULT
	water.target_rough = 0.0
	water.splash(water.BOBBER, 2.0)
	rod.play("reel")

	var fish = current_fish
	var kg = lerpf(fish["min_kg"], fish["max_kg"], pow(randf(), 2))
	var size_text = "%.1f kg" % kg
	if kg < 1.0:
		size_text = "%d g" % roundi(kg * 1000)

	message.text = "You caught: " + fish["name"] + " (" + size_text + ")"
	fish_icon.texture = fish["icon"]
	fish_icon.show()

	await get_tree().create_timer(0.6).timeout
	minigame.hide()
	await get_tree().create_timer(1.9).timeout
	message.text = ""
	fish_icon.hide()

	if bucket.can_fit(kg):
		await throw_fish(fish)
		bucket.add_fish(fish, kg)
	else:
		bucket.discover(fish)
		message.text = "Too heavy for the bucket! Released."
		await get_tree().create_timer(2.0).timeout

	finish()

func throw_fish(fish):
	var flying = Sprite2D.new()
	flying.texture = fish["icon"]
	get_parent().add_child(flying)

	# Start exactly where the fish was being shown
	var shown_at = fish_icon.position + fish_icon.size / 2
	var start = get_canvas_transform().affine_inverse() * shown_at
	var target = bucket.position + Vector2(0, -14)
	flying.position = start

	var tween = create_tween()
	tween.tween_method(move_fish.bind(flying, start, target), 0.0, 1.0, 1.0)
	await tween.finished
	flying.queue_free()

func move_fish(t, flying, start, target):
	flying.position = start.lerp(target, t) + Vector2(0, -40 * sin(PI * t))
	flying.rotation = -(TAU * 2 + PI / 2) * t    # spins backward, lands head up
	flying.scale = Vector2.ONE * lerpf(1.0, 0.6, t)

func end_fishing(text):
	state = State.RESULT
	water.target_rough = 0.0
	water.splash(water.BOBBER, 0.6)
	bite_mark.hide()
	message.text = text
	rod.play("reel")
	await get_tree().create_timer(1.5).timeout
	finish()

func finish():
	message.text = ""
	minigame.hide()
	rod.play("idle")
	player.busy = false
	state = State.IDLE

func pick_fish():
	var total = 0
	for fish in fish_list:
		total += fish["weight"]

	var roll = randf() * total

	for fish in fish_list:
		roll -= fish["weight"]
		if roll <= 0:
			return fish

	return fish_list.back()
