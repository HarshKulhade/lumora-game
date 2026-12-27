extends Control

var progress := 0.0:
	set(v):
		progress = v
		queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var r := size.x / 2.0
	draw_circle(c, r, Color(0.13, 0.1, 0.2, 0.85))
	draw_arc(c, r - 14.0, 0.0, TAU, 64, Color(0.31, 0.25, 0.47), 9.0, true)
	if progress > 0.0:
		draw_arc(c, r - 14.0, -PI / 2.0, -PI / 2.0 + TAU * progress, 64, Color(0.98, 0.82, 0.47), 9.0, true)
