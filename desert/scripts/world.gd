extends Node2D

const DIR = "res://desert/"

var tumble_timer = 2.0
var tumbleweeds = []
var tumble_frames

func _ready():
	setup_window()
	setup_input()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var background = Sprite2D.new()
	background.texture = tex("art/environment/background.png")
	background.centered = false
	add_child(background)

	var water = load(DIR + "scripts/water.gd").new()
	add_child(water)

	var camera = Camera2D.new()
	camera.position = Vector2(144, 81)
	camera.zoom = Vector2(4, 4)
	add_child(camera)

	# Palm: the clean sheet is drawn at double size
	var palm = animated(frames_from({"default": ["art/environment/palm_clean_sheet.png", 40, 17, true]}))
	palm.scale = Vector2(0.5, 0.5)
	palm.position = Vector2(39, 98)

	# Floor the cowboy stands on (sand and dock)
	var floor_body = StaticBody2D.new()
	floor_body.position = Vector2(102, 140)
	floor_body.add_child(box(Vector2(244, 20)))
	add_child(floor_body)

	var bucket = load(DIR + "scripts/bucket.gd").new()
	bucket.position = Vector2(170, 116)
	add_child(bucket)

	var fishing = load(DIR + "scripts/fishing.gd").new()
	fishing.position = Vector2(207, 124)
	fishing.bucket = bucket
	fishing.water = water
	add_child(fishing)
	fishing.rod.sprite_frames = frames_from({
		"idle": ["art/fishing/western_cast_sheet.png", 9, 1, false, 1],
		"cast": ["art/fishing/western_cast_sheet.png", 9, 10, false],
		"reel": ["art/fishing/western_reel_sheet.png", 9, 10, false],
	})
	fishing.rod.play("idle")

	var player = make_player()
	fishing.player = player

	tumble_frames = frames_from({"default": ["art/environment/tumbleweed_roll_sheet.png", 8, 11, true]})

	for spot in [Vector2(50, 50), Vector2(150, 75), Vector2(240, 55)]:
		var wind = animated(frames_from({"default": ["art/environment/wind_gust_realistic_sheet.png", 40, 17, true]}))
		wind.position = spot
		wind.frame = randi() % 40

func _process(delta):
	# A new tumbleweed rolls in from the left now and then
	tumble_timer -= delta
	if tumble_timer <= 0:
		tumble_timer = randf_range(5.0, 10.0)
		var weed = animated(tumble_frames)
		weed.position = Vector2(-16, 118)
		tumbleweeds.append(weed)

	for weed in tumbleweeds.duplicate():
		weed.position.x += 45.0 * delta
		weed.position.y = 118 - abs(sin(weed.position.x / 9.0)) * 5.0
		weed.modulate.a = clamp((165.0 - weed.position.x) / 20.0, 0.0, 1.0)
		if weed.position.x > 165:
			tumbleweeds.erase(weed)
			weed.queue_free()

func make_player():
	var player = CharacterBody2D.new()
	player.set_script(load(DIR + "scripts/player.gd"))
	player.position = Vector2(90, 105)

	var shape = box(Vector2(14, 50))
	shape.position = Vector2(0, -1)
	player.add_child(shape)

	var body = AnimatedSprite2D.new()
	body.name = "Body"
	body.sprite_frames = frames_from({
		"idle": ["art/player/cowboy_idle_noarm_sheet.png", 4, 5, true],
		"walk": ["art/player/cowboy_walk_noarm_sheet.png", 6, 9, true],
		"jump": ["art/player/cowboy_jump_noarm_sheet.png", 6, 9, false],
	})
	player.add_child(body)

	var pivot = Node2D.new()
	pivot.name = "ArmPivot"
	pivot.position = Vector2(2, -9)
	player.add_child(pivot)

	var arm = Sprite2D.new()
	arm.texture = tex("art/player/cowboy_arm.png")
	arm.position = Vector2(3, 0)
	pivot.add_child(arm)

	var gun = AnimatedSprite2D.new()
	gun.set_script(load(DIR + "scripts/gun.gd"))
	gun.name = "Gun"
	gun.position = Vector2(14, -4)
	gun.scale = Vector2(0.5, 0.5)
	gun.sprite_frames = frames_from({
		"idle": ["art/gun/revolver_fire_v2_sheet.png", 7, 5, false, 1],
		"fire": ["art/gun/revolver_fire_v2_sheet.png", 7, 15, false],
		"reload": ["art/gun/revolver_reload_v2_sheet.png", 12, 10, false],
	})
	for spot in [["Muzzle", Vector2(12, -4)], ["Eject", Vector2(-8, -1)]]:
		var marker = Marker2D.new()
		marker.name = spot[0]
		marker.position = spot[1]
		gun.add_child(marker)
	pivot.add_child(gun)

	add_child(player)
	return player

# ---------- helpers ----------

func tex(file):
	return load(DIR + file)

func box(size):
	var shape = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	return shape

func animated(frames):
	var sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	add_child(sprite)
	sprite.play("default")
	return sprite

# Each entry: [sheet file, frames in the sheet, FPS, loop, frames to use (optional)]
func frames_from(animations):
	var frames = SpriteFrames.new()
	for anim in animations:
		var info = animations[anim]
		var sheet = tex(info[0])
		var width = sheet.get_width() / info[1]
		var used = info[4] if info.size() > 4 else info[1]
		if not frames.has_animation(anim):
			frames.add_animation(anim)
		frames.set_animation_speed(anim, info[2])
		frames.set_animation_loop(anim, info[3])
		for i in range(used):
			var piece = AtlasTexture.new()
			piece.atlas = sheet
			piece.region = Rect2(i * width, 0, width, sheet.get_height())
			frames.add_frame(anim, piece)
	return frames

func setup_window():
	var window = get_window()
	window.content_scale_size = Vector2i(1152, 648)
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP

# Own action names, so nothing in your Input Map gets in the way
func setup_input():
	var keys = {"d_left": KEY_A, "d_right": KEY_D, "d_jump": KEY_SPACE, "d_fish": KEY_E, "d_reload": KEY_R}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var event = InputEventKey.new()
			event.physical_keycode = keys[action]
			InputMap.action_add_event(action, event)
	if not InputMap.has_action("d_shoot"):
		InputMap.add_action("d_shoot")
		var click = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("d_shoot", click)
