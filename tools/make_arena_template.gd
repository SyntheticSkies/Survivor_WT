extends SceneTree
## Writes docs/arena_template.png: a 640x360 guide for drawing the arena in Aseprite.
## Run: godot --headless --path . -s res://tools/make_arena_template.gd
## Colours: red = HUD strip (keep calm, UI sits here), brown = walls, green = walkable floor
## with a 16 px tile grid.

func _initialize() -> void:
	var arena_script: Script = load("res://scripts/arena.gd")
	var screen: Vector2 = arena_script.SCREEN
	var rect: Rect2 = arena_script.RECT
	var hud: float = arena_script.HUD_HEIGHT
	var img := Image.create(int(screen.x), int(screen.y), false, Image.FORMAT_RGBA8)
	img.fill(Color("6b4a3a"))                                     # walls
	img.fill_rect(Rect2i(0, 0, int(screen.x), int(hud)), Color("a33b3b"))  # HUD strip
	img.fill_rect(Rect2i(rect), Color("4f7a4a"))                    # floor
	for x in range(int(rect.position.x), int(rect.end.x) + 1, 16):  # tile grid
		for y in range(int(rect.position.y), int(rect.end.y)):
			img.set_pixel(mini(x, int(rect.end.x) - 1), y, Color("6f9a68"))
	for y in range(int(rect.position.y), int(rect.end.y) + 1, 16):
		for x in range(int(rect.position.x), int(rect.end.x)):
			img.set_pixel(x, mini(y, int(rect.end.y) - 1), Color("6f9a68"))
	img.save_png("res://docs/arena_template.png")
	print("wrote docs/arena_template.png ", img.get_size(), " floor ", rect)
	quit()
