extends Node2D

# Animated pond: rolling waves, ripples, splashes and a thrashing fish
const SURFACE = 136
const BOBBER = Vector2(269, 135)
const WATER = Color("#3D6E8F")
const DEEP = Color("#2B5470")
const LIGHT = Color("#8FC3D9")
const MID = Color("#6FA8C9")
const FOAM = Color("#E8F6FA")

var rough = 0.0          # 0 = calm, 1 = fighting a fish
var target_rough = 0.0
var phase = 0.0
var drops = []
var rings = []
var next_splash = 0.0

func splash(at, strength):
	rings.append({"pos": Vector2(at.x, SURFACE + 1), "age": 0.0, "size": strength})
	for i in int(12 * strength):
		var velocity = Vector2(randf_range(-28, 28), randf_range(-65, -25)) * sqrt(strength)
		drops.append({"pos": at, "vel": velocity})

func _process(delta):
	rough = move_toward(rough, target_rough, delta * 3.0)
	phase += delta * (2.5 + rough * 7.0)

	# Random splashes while the fish fights
	if target_rough > 0.8:
		next_splash -= delta
		if next_splash <= 0:
			next_splash = randf_range(0.15, 0.4)
			splash(BOBBER + Vector2(randf_range(-18, 14), 0), randf_range(0.4, 0.9))

	for drop in drops:
		drop["vel"].y += 220.0 * delta
		drop["pos"] += drop["vel"] * delta
	drops = drops.filter(func(d): return d["pos"].y < SURFACE + 2 or d["vel"].y < 0)

	for ring in rings:
		ring["age"] += delta
	rings = rings.filter(func(r): return r["age"] < 1.0)

	queue_redraw()

func dot(x, y, color):
	# Skip the dock posts so the water doesn't paint over them
	for post in [176, 196, 218]:
		if x >= post and x <= post + 4 and y < 153:
			return
	# Stay inside the pond
	var left = 184.0 - (y - SURFACE) * 2.0 if y < 142 else 172.0 - (y - 142) * 0.3
	if x < left or x > 287 or y > 161:
		return
	draw_rect(Rect2(x, y, 1, 1), color)

func _draw():
	draw_waves()
	draw_ripples()
	if rough > 0.4:
		draw_fish_shadow()
	draw_rings()
	for drop in drops:
		draw_rect(Rect2(drop["pos"].round(), Vector2.ONE), FOAM)

func draw_waves():
	for x in range(184, 288):
		var height = 0.8 + rough * 2.0
		var wave = sin(x * 0.22 - phase) + 0.4 * sin(x * 0.55 + phase * 1.7)
		var y = SURFACE + roundi(wave * height * 0.7)
		if x <= 224:
			y = maxi(y, SURFACE)    # calm under the dock
		for fill in range(mini(y, SURFACE), maxi(y, SURFACE) + 3):
			dot(x, fill, WATER)
		dot(x, y, FOAM if rough > 0.5 and wave > 0.8 else LIGHT)

func draw_ripples():
	for i in int(16 + rough * 20):
		var y = 141 + (i * 7) % 20
		var x = 174 + fposmod(i * 37 + phase * (2.0 + i % 3), 112.0)
		var length = 2 + int((sin(phase * 0.8 + i) + 1.0) * 2.5)
		var lift = roundi(sin(phase + i) * rough * 2.0)
		for k in length:
			dot(int(x) + k, y + lift, MID if i % 3 else LIGHT)

func draw_fish_shadow():
	var center = BOBBER + Vector2(cos(phase * 0.9) * 15, 11 + sin(phase * 1.8) * 4)
	var heading = -1 if sin(phase * 0.9) > 0 else 1
	for x in range(-7, 8):
		var half = roundi(3.0 * sqrt(1.0 - pow(x / 7.5, 2)))
		for y in range(-half, half + 1):
			dot(int(center.x) + x * heading, int(center.y) + y, DEEP)
	for y in range(-3, 4):    # tail
		dot(int(center.x) - 9 * heading, int(center.y) + y, DEEP)
		dot(int(center.x) - 8 * heading, int(center.y) + y / 2, DEEP)

func draw_rings():
	for ring in rings:
		var radius = 3.0 + ring["age"] * 20.0 * ring["size"]
		var color = FOAM
		color.a = 1.0 - ring["age"]
		for i in 48:
			var angle = TAU * i / 48.0
			var point = ring["pos"] + Vector2(cos(angle), sin(angle) * 0.22) * radius
			dot(roundi(point.x), roundi(point.y), color)
