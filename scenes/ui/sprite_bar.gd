class_name SpriteBar
extends Control
## HUD bar built from an exported Aseprite file.
##
## Layered art (preferred): <base>_under.png, <base>_progress.png, <base>_over.png
## Single image fallback:   <base>.png is used as the fill, a darkened copy as background.
##
## When the value drops, a pale "trail" shows the lost part and shrinks after a short delay.

const TRAIL_DELAY := 0.35
const TRAIL_DURATION := 0.4

var _fill: TextureProgressBar
var _trail: TextureProgressBar
var _tween: Tween


## `base_path` without extension, e.g. "res://assets/sprites/bars/HP_bar".
func setup(base_path: String) -> void:
	var layered := ResourceLoader.exists(base_path + "_progress.png")
	var progress: Texture2D = load(base_path + ("_progress.png" if layered else ".png"))
	size = progress.get_size()
	mouse_filter = MOUSE_FILTER_IGNORE

	var under := TextureRect.new()
	if layered and ResourceLoader.exists(base_path + "_under.png"):
		under.texture = load(base_path + "_under.png")
	elif not layered:
		under.texture = progress
		under.modulate = Color(0.25, 0.25, 0.3)
	add_child(under)

	_trail = _make_bar(_white_silhouette(progress))
	_trail.tint_progress = Color(1.0, 0.95, 0.8, 0.85)
	_fill = _make_bar(progress)

	if layered and ResourceLoader.exists(base_path + "_over.png"):
		var over := TextureRect.new()
		over.texture = load(base_path + "_over.png")
		add_child(over)


func _make_bar(texture: Texture2D) -> TextureProgressBar:
	var bar := TextureProgressBar.new()
	bar.texture_progress = texture
	bar.step = 0.0
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bar)
	return bar


## White copy of the texture's opaque pixels, minus a 1px border (so the frame stays visible).
static func _white_silhouette(texture: Texture2D) -> Texture2D:
	var src := texture.get_image()
	var img := Image.create(src.get_width(), src.get_height(), false, Image.FORMAT_RGBA8)
	for y in range(1, src.get_height() - 1):
		for x in range(1, src.get_width() - 1):
			if src.get_pixel(x, y).a > 0.5:
				img.set_pixel(x, y, Color.WHITE)
	return ImageTexture.create_from_image(img)


func set_values(value: float, max_value: float) -> void:
	var dropped := value < _fill.value and is_equal_approx(max_value, _fill.max_value)
	for bar in [_fill, _trail]:
		bar.max_value = max_value
	_fill.value = value
	if _tween:
		_tween.kill()
	if dropped:
		_tween = create_tween()
		_tween.tween_interval(TRAIL_DELAY)
		_tween.tween_property(_trail, "value", value, TRAIL_DURATION)
	else:
		_trail.value = value
