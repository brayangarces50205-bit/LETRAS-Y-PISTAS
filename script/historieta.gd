@tool
extends Control


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#1d1730"))
	draw_circle(Vector2(485, 275), 45, Color("#7274aa"), true, -1.0, true)
	draw_arc(Vector2(485, 275), 60, -0.25, PI - 0.20, 36, Color("#d9bbf5"), 4.0, true)
	for punto in [Vector2(440, 220), Vector2(526, 214), Vector2(549, 246), Vector2(425, 307)]:
		draw_circle(punto, 3, Color("#ebe0aa"), true, -1.0, true)
	var cubo := Rect2(780, 242, 83, 83)
	draw_circle(cubo.get_center(), 67, Color("#a48258"), true, -1.0, true)
	draw_rect(cubo, Color("#ebcd79"))
	draw_rect(cubo, Color("#e9ddb3"), false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(780, 302), "?", HORIZONTAL_ALIGNMENT_CENTER, 83, 50, Color("#352d41"))
