extends Control

var appearance: Dictionary = {}

func _ready() -> void:
	custom_minimum_size = Vector2(0, 190)
	queue_redraw()

func _draw() -> void:
	var center := Vector2(size.x * 0.5, 96.0)
	var skin := _skin_color(str(appearance.get("skin", "گندمی")))
	var hair := _hair_color(str(appearance.get("hair", "مشکی")))
	var outfit := _outfit_color(str(appearance.get("clothes", "شنل شاهنشاهی")))
	var eye := _eye_color(str(appearance.get("eyes", "قهوه‌ای")))
	# Portrait medallion and shoulders.
	draw_circle(center + Vector2(0, 3), 83, Color("#edf4ef"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-68, 91), center + Vector2(-55, 55),
		center + Vector2(-29, 42), center + Vector2(29, 42),
		center + Vector2(55, 55), center + Vector2(68, 91)
	]), outfit)
	# Neck and ears.
	draw_rect(Rect2(center + Vector2(-12, 27), Vector2(24, 31)), skin)
	draw_circle(center + Vector2(-34, -1), 10, skin)
	draw_circle(center + Vector2(34, -1), 10, skin)
	# Face.
	draw_circle(center + Vector2(0, -7), 37, skin)
	# Hair silhouette and style.
	var hair_top := PackedVector2Array([
		center + Vector2(-38, -7), center + Vector2(-36, -34),
		center + Vector2(-20, -48), center + Vector2(4, -50),
		center + Vector2(29, -39), center + Vector2(39, -15),
		center + Vector2(27, -25), center + Vector2(7, -29),
		center + Vector2(-12, -24)
	])
	draw_colored_polygon(hair_top, hair)
	var style_name := str(appearance.get("hair_style", "موج‌دار"))
	if style_name == "بلند" or style_name == "بافته":
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(-36, -18), center + Vector2(-44, 30),
			center + Vector2(-31, 42), center + Vector2(-25, 4)
		]), hair)
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(36, -18), center + Vector2(44, 30),
			center + Vector2(31, 42), center + Vector2(25, 4)
		]), hair)
	# Eyes, brows, nose and smile.
	draw_line(center + Vector2(-23, -8), center + Vector2(-9, -10), hair.darkened(0.2), 3.0, true)
	draw_line(center + Vector2(9, -10), center + Vector2(23, -8), hair.darkened(0.2), 3.0, true)
	draw_circle(center + Vector2(-16, 1), 4, eye)
	draw_circle(center + Vector2(16, 1), 4, eye)
	draw_circle(center + Vector2(-16, 1), 1.5, Color("#202b25"))
	draw_circle(center + Vector2(16, 1), 1.5, Color("#202b25"))
	draw_line(center + Vector2(0, 5), center + Vector2(-2, 17), skin.darkened(0.28), 2.0, true)
	draw_arc(center + Vector2(0, 17), 10, 0.25, PI - 0.25, 16, Color("#8f514b"), 2.0, true)
	# Collar.
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-22, 46), center + Vector2(0, 66),
		center + Vector2(22, 46), center + Vector2(0, 39)
	]), Color("#f3eee1"))
	# Optional crown / accessory.
	var accessory := str(appearance.get("accessory", "تاج طلایی"))
	if accessory.find("تاج") >= 0:
		var crown_color := Color("#d6ad61") if accessory == "تاج طلایی" else Color("#b9c3c8")
		draw_colored_polygon(PackedVector2Array([
			center + Vector2(-27, -43), center + Vector2(-30, -61),
			center + Vector2(-12, -51), center + Vector2(0, -67),
			center + Vector2(12, -51), center + Vector2(30, -61),
			center + Vector2(27, -43)
		]), crown_color)
		draw_rect(Rect2(center + Vector2(-27, -45), Vector2(54, 7)), crown_color)
	elif accessory == "گردنبند":
		draw_arc(center + Vector2(0, 53), 19, 0.2, PI - 0.2, 20, Color("#d6ad61"), 3.0, true)
	# Small identity mark.
	draw_circle(center + Vector2(0, 84), 4, Color("#ffffff"))

func _skin_color(value: String) -> Color:
	match value:
		"روشن": return Color("#f2d5bd")
		"سبزه": return Color("#b87954")
		"تیره": return Color("#80533f")
		_: return Color("#d5a47d")

func _hair_color(value: String) -> Color:
	match value:
		"قهوه‌ای": return Color("#65442f")
		"خرمایی": return Color("#a65d36")
		"نقره‌ای": return Color("#aeb6bb")
		"طلایی": return Color("#c59b45")
		_: return Color("#302923")

func _eye_color(value: String) -> Color:
	match value:
		"سبز": return Color("#56836a")
		"آبی": return Color("#5685aa")
		"خاکستری": return Color("#89969a")
		_: return Color("#674833")

func _outfit_color(value: String) -> Color:
	match value:
		"لباس رسمی": return Color("#3d6580")
		"زره تشریفاتی": return Color("#78858b")
		"جامه درباری": return Color("#74518b")
		"لباس ساده": return Color("#8b765f")
		_: return Color("#356b58")
