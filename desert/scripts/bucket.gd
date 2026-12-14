extends Node2D

const BUCKET = preload("res://desert/art/fishing/fish_bucket_v2.png")

var max_load = 200.0    # kg
var load_kg = 0.0
var counts = {}
var icons = {}
var total_species = 10

var back = Sprite2D.new()
var fish_layer = Node2D.new()
var front = Sprite2D.new()
var panel = PanelContainer.new()
var list = VBoxContainer.new()

func _ready():
	back.texture = BUCKET
	front.texture = make_front()
	add_child(back)
	add_child(fish_layer)
	add_child(front)    # drawn last, so it covers the fish bodies

	var layer = CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	layer.add_child(panel)
	panel.add_child(list)
	panel.hide()
	refresh()

func make_front():
	# Keep only the pixels below the front lip of the bucket
	var img = BUCKET.get_image()
	img.convert(Image.FORMAT_RGBA8)
	for x in 32:
		var dx = (x - 15.5) / 11.5
		var lip = 10.5
		if abs(dx) < 1.0:
			lip += 2.5 * sqrt(1.0 - dx * dx)
		for y in 32:
			if y < lip:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	return ImageTexture.create_from_image(img)

func _process(_delta):
	panel.visible = back.get_rect().has_point(back.get_local_mouse_position())
	if panel.visible:
		var screen = get_global_transform_with_canvas().origin
		panel.position.x = max(8.0, screen.x - panel.size.x / 2)
		panel.position.y = max(8.0, screen.y - 90 - panel.size.y)

func can_fit(kg):
	return load_kg + kg <= max_load

func discover(fish):
	var fish_name = fish["name"]
	counts[fish_name] = counts.get(fish_name, 0)
	icons[fish_name] = fish["icon"]
	refresh()

func add_fish(fish, kg):
	discover(fish)
	counts[fish["name"]] += 1
	load_kg += kg

	var small = Sprite2D.new()
	small.texture = fish["icon"]
	small.scale = Vector2(0.6, 0.6)
	small.rotation = -PI / 2 + randf_range(-0.35, 0.35)    # head up
	small.position = Vector2(randf_range(-6, 6), -14)
	fish_layer.add_child(small)

	var rest_y = lerpf(-1.0, -5.0, load_kg / max_load) + randf_range(-1, 1)
	create_tween().tween_property(small, "position:y", rest_y, 0.25)

	if fish_layer.get_child_count() > 25:
		fish_layer.get_child(0).queue_free()
	refresh()

func refresh():
	for child in list.get_children():
		list.remove_child(child)
		child.queue_free()

	var title = Label.new()
	title.text = "Discovered: %d / %d\nLoad: %.1f / %.0f kg" % [counts.size(), total_species, load_kg, max_load]
	list.add_child(title)

	for fish_name in counts:
		var row = HBoxContainer.new()
		var icon = TextureRect.new()
		icon.texture = icons[fish_name]
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(32, 32)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		row.add_child(icon)
		var label = Label.new()
		label.text = "%s x%d" % [fish_name, counts[fish_name]]
		row.add_child(label)
		list.add_child(row)

	panel.reset_size()
