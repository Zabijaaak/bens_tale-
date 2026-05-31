extends Node2D
class_name Projectile

var target: Node2D = null
var damage: float = 20.0
var speed: float = 520.0
var effect: String = ""
var radius: float = 5.0
var color: Color = Color(1.0, 0.82, 0.22)

func setup(p_target: Node2D, p_damage: float, p_effect: String, p_color: Color) -> void:
	target = p_target
	damage = p_damage
	effect = p_effect
	color = p_color
	if effect == "shock":
		radius = 6.5

func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		queue_free()
		return
	var to_target: Vector2 = target.global_position - global_position
	if to_target.length() < 12.0:
		_hit_target()
		queue_free()
		return
	global_position += to_target.normalized() * speed * delta
	rotation = to_target.angle()
	queue_redraw()

func _hit_target() -> void:
	if target != null and is_instance_valid(target) and target.has_method("take_damage"):
		target.take_damage(damage, effect)
	if effect == "shock":
		var game_root: Node = get_tree().get_first_node_in_group("game_root")
		if game_root != null and game_root.has_method("apply_area_damage"):
			game_root.apply_area_damage(global_position, damage * 0.42, 78.0, target)

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius + 3.0, Color(color.r, color.g, color.b, 0.18))
	draw_circle(Vector2.ZERO, radius, color)
	if effect == "shock":
		draw_line(Vector2(-13, -3), Vector2(-3, 4), Color(color.r, color.g, color.b, 0.75), 3.0)
		draw_line(Vector2(-3, 4), Vector2(5, -4), Color(color.r, color.g, color.b, 0.75), 3.0)
		draw_line(Vector2(5, -4), Vector2(13, 3), Color(color.r, color.g, color.b, 0.75), 3.0)
	else:
		draw_line(Vector2(-10, 0), Vector2(4, 0), Color(color.r, color.g, color.b, 0.55), 3.0)
