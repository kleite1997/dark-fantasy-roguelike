class_name PlaceholderArt
## Procedural stand-in for HD anime character frames (ADR 0007 option B: baked frames on a lit quad).
## Real art replaces this; the pipeline (views, mirroring, frame swap, lighting, shadows) is what is tested.
## Views: "front" = front three-quarter, "back" = back three-quarter. Left-facing variants are mirrored.

const W: int = 128
const H: int = 192
const FRAMES: Dictionary = {"idle": 2, "run": 4, "attack": 3, "dodge": 1}

static var _cache: Dictionary = {}


static func texture(palette: Dictionary, anim: String, view: String, mirrored: bool, index: int) -> Texture2D:
	var key := "%s|%s|%s|%s|%d" % [palette.get("id", "x"), anim, view, mirrored, index]
	if _cache.has(key):
		return _cache[key]
	var img := _draw(palette, anim, view, index)
	if mirrored:
		img.flip_x()
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func _draw(p: Dictionary, anim: String, view: String, index: int) -> Image:
	var img := Image.create_empty(W, H, true, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var bob := 0
	var stride := 0
	if anim == "idle":
		bob = 2 if index % 2 == 1 else 0
	elif anim == "run":
		bob = ([0, 4, 0, 4] as Array)[index]
		stride = ([-8, 0, 8, 0] as Array)[index]
	elif anim == "dodge":
		bob = 18
	var lean := 10 if anim == "dodge" else 0
	var outline: Color = Color(0.05, 0.03, 0.05)
	var skin: Color = p["skin"]
	var hair: Color = p["hair"]
	var cloth: Color = p["cloth"]
	var accent: Color = p["accent"]
	var cx := W / 2 + lean
	# legs
	_ellipse(img, cx - 12 + stride, H - 22, 9, 22, outline)
	_ellipse(img, cx + 12 - stride, H - 22, 9, 22, outline)
	_ellipse(img, cx - 12 + stride, H - 22, 7, 20, cloth.darkened(0.4))
	_ellipse(img, cx + 12 - stride, H - 22, 7, 20, cloth.darkened(0.4))
	# coat
	_ellipse(img, cx, 112 + bob, 34, 52, outline)
	_ellipse(img, cx, 112 + bob, 32, 50, cloth)
	_rect(img, cx - 3, 70 + bob, 6, 80, accent if view == "front" else cloth.darkened(0.25))
	# head
	_ellipse(img, cx, 44 + bob, 26, 28, outline)
	if view == "front":
		_ellipse(img, cx + 4, 48 + bob, 22, 23, skin)
		_ellipse(img, cx - 4, 34 + bob, 25, 16, hair)
		_rect(img, cx + 6, 48 + bob, 5, 7, accent)
		_rect(img, cx + 17, 48 + bob, 4, 7, accent)
	else:
		_ellipse(img, cx, 44 + bob, 24, 26, hair)
		_ellipse(img, cx - 6, 70 + bob, 14, 18, hair.darkened(0.15))
	# weapon
	if anim == "attack":
		var reach: int = [10, 44, 30][index]
		_rect(img, cx + 20, 96 + bob - index * 6, reach, 6, Color(0.85, 0.88, 0.95))
	return img


static func _ellipse(img: Image, cx: int, cy: int, rx: int, ry: int, c: Color) -> void:
	for y: int in range(maxi(cy - ry, 0), mini(cy + ry + 1, H)):
		for x: int in range(maxi(cx - rx, 0), mini(cx + rx + 1, W)):
			var dx := float(x - cx) / rx
			var dy := float(y - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				img.set_pixel(x, y, c)


static func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	img.fill_rect(Rect2i(x, y, w, h).intersection(Rect2i(0, 0, W, H)), c)
