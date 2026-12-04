extends Control

# نقشه شماتیک و آفلاین منطقه؛ انتخاب سیاسی استان‌ها در رابط اصلی انجام می‌شود.
func _ready() -> void:
	custom_minimum_size = Vector2(320, 250)
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color("#102b36"), true)
	_poly([Vector2(0.08,0.22),Vector2(0.24,0.12),Vector2(0.38,0.18),Vector2(0.42,0.32),Vector2(0.32,0.42),Vector2(0.16,0.38)], Color("#536b61"), w, h)
	_poly([Vector2(0.36,0.18),Vector2(0.60,0.12),Vector2(0.84,0.24),Vector2(0.88,0.45),Vector2(0.72,0.62),Vector2(0.52,0.55),Vector2(0.40,0.40)], Color("#9b7846"), w, h)
	_poly([Vector2(0.24,0.43),Vector2(0.46,0.48),Vector2(0.52,0.74),Vector2(0.40,0.94),Vector2(0.18,0.82),Vector2(0.12,0.60)], Color("#78634a"), w, h)
	_poly([Vector2(0.08,0.40),Vector2(0.24,0.42),Vector2(0.28,0.62),Vector2(0.18,0.70),Vector2(0.06,0.58)], Color("#637c72"), w, h)
	_poly([Vector2(0.02,0.28),Vector2(0.09,0.25),Vector2(0.12,0.60),Vector2(0.07,0.74),Vector2(0.01,0.65)], Color("#9a845c"), w, h)
	_line([Vector2(0.36,0.18),Vector2(0.38,0.38),Vector2(0.52,0.55)], w, h)
	_line([Vector2(0.60,0.12),Vector2(0.62,0.34),Vector2(0.72,0.62)], w, h)
	_line([Vector2(0.24,0.42),Vector2(0.32,0.58),Vector2(0.40,0.94)], w, h)
	draw_string(ThemeDB.fallback_font, Vector2(w*0.56,h*0.34), "فلات ایران", HORIZONTAL_ALIGNMENT_CENTER, -1, 16, Color("#fff0cf"))
	draw_string(ThemeDB.fallback_font, Vector2(w*0.20,h*0.30), "آناتولی", HORIZONTAL_ALIGNMENT_CENTER, -1, 13, Color("#f4ead8"))
	draw_string(ThemeDB.fallback_font, Vector2(w*0.22,h*0.66), "عربستان", HORIZONTAL_ALIGNMENT_CENTER, -1, 13, Color("#f4ead8"))
	draw_string(ThemeDB.fallback_font, Vector2(w*0.10,h*0.52), "مصر", HORIZONTAL_ALIGNMENT_CENTER, -1, 12, Color("#f4ead8"))
	draw_circle(Vector2(w*0.52,h*0.40), 5.0, Color("#e6bd70"))
	draw_circle(Vector2(w*0.45,h*0.31), 4.0, Color("#e6bd70"))

func _poly(points: Array, color: Color, w: float, h: float) -> void:
	var scaled := PackedVector2Array()
	for point in points: scaled.append(Vector2(point.x*w, point.y*h))
	draw_colored_polygon(scaled, color)
	draw_polyline(scaled, Color("#c9b48b"), 1.5, true)

func _line(points: Array, w: float, h: float) -> void:
	var scaled := PackedVector2Array()
	for point in points: scaled.append(Vector2(point.x*w, point.y*h))
	draw_polyline(scaled, Color("#d8c6a0"), 1.2, true)
