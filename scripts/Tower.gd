extends Node2D
class_name Tower

var game: Node = null
var tower_type: String = "archer"
var display_name: String = "Pastelková věž"
var range: float = 155.0
var damage: float = 22.0
var fire_rate: float = 0.85
var cooldown: float = 0.0
var level: int = 1
var upgrade_cost: int = 45
var effect: String = ""
var projectile_color: Color = Color(1.0, 0.82, 0.22)
var base_color: Color = Color(0.42, 0.30, 0.18)
var top_color: Color = Color(0.82, 0.72, 0.45)
var selected: bool = false

func setup(p_type: String, p_game: Node) -> void:
	game = p_game
	tower_type = p_type
	match tower_type:
		"archer":
			display_name = "Pastelková věž"; range = 165.0; damage = 18.0; fire_rate = 0.82; upgrade_cost = 55; effect = ""
			projectile_color = Color(1.0, 0.20, 0.25); base_color = Color(0.95, 0.55, 0.22); top_color = Color(1.0, 0.88, 0.30)
		"mage":
			display_name = "Bublifuková věž"; range = 138.0; damage = 13.0; fire_rate = 1.20; upgrade_cost = 70; effect = "slow"
			projectile_color = Color(0.45, 0.82, 1.0); base_color = Color(0.38, 0.72, 0.96); top_color = Color(0.80, 0.95, 1.0)
		"cannon":
			display_name = "Polštářový kanón"; range = 118.0; damage = 42.0; fire_rate = 1.85; upgrade_cost = 85; effect = "poison"
			projectile_color = Color(0.95, 0.78, 0.62); base_color = Color(0.82, 0.52, 0.38); top_color = Color(1.0, 0.80, 0.62)
		"storm":
			display_name = "Duplo maják"; range = 155.0; damage = 25.0; fire_rate = 1.08; upgrade_cost = 100; effect = "shock"
			projectile_color = Color(0.35, 0.52, 1.0); base_color = Color(0.25, 0.45, 0.95); top_color = Color(0.95, 0.28, 0.28)
	add_to_group("towers")
	queue_redraw()

func _process(delta: float) -> void:
	cooldown -= delta
	if cooldown <= 0.0:
		var enemy: Node2D = _find_target()
		if enemy != null:
			_shoot(enemy)
			cooldown = fire_rate
	queue_redraw()

func _find_target() -> Node2D:
	var best: Node2D = null
	var best_progress: float = -9999.0
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy == null or not is_instance_valid(enemy):
			continue
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance <= range:
			var progress: float = 0.0
			if enemy.has_method("get_path_progress"):
				progress = enemy.get_path_progress()
			if progress > best_progress:
				best_progress = progress
				best = enemy
	return best

func _shoot(enemy: Node2D) -> void:
	if game != null and game.has_method("spawn_projectile"):
		game.spawn_projectile(global_position, enemy, damage, effect, projectile_color)

func can_upgrade() -> bool:
	return level < 3

func upgrade() -> void:
	if not can_upgrade():
		return
	level += 1
	damage *= 1.28
	range += 12.0
	fire_rate = max(0.45, fire_rate * 0.91)
	upgrade_cost = int(upgrade_cost * 1.70)
	queue_redraw()

func _draw() -> void:
	if selected:
		draw_circle(Vector2.ZERO, range, Color(0.75, 0.68, 0.28, 0.12))
		draw_arc(Vector2.ZERO, range, 0, TAU, 96, Color(0.95, 0.82, 0.32, 0.45), 2.0)
	# Shadow and toy base.
	draw_circle(Vector2(4, 7), 31, Color(0, 0, 0, 0.22))
	draw_rect(Rect2(Vector2(-23, -4), Vector2(46, 35)), base_color)
	draw_rect(Rect2(Vector2(-27, -15), Vector2(54, 14)), top_color)
	# Crenellation.
	for x in [-22, -8, 8, 22]:
		draw_rect(Rect2(Vector2(x - 4, -25), Vector2(8, 13)), top_color)
	# Type symbol.
	if tower_type == "archer":
		draw_line(Vector2(-15, -33), Vector2(16, -33), Color(0.24, 0.18, 0.12), 3.0)
		draw_line(Vector2(16, -33), Vector2(6, -41), Color(0.24, 0.18, 0.12), 3.0)
	elif tower_type == "mage":
		draw_circle(Vector2(0, -34), 9, projectile_color)
		draw_circle(Vector2(0, -34), 15, Color(projectile_color.r, projectile_color.g, projectile_color.b, 0.22))
	elif tower_type == "storm":
		draw_line(Vector2(-15, -39), Vector2(-3, -31), projectile_color, 4.0)
		draw_line(Vector2(-3, -31), Vector2(-10, -31), projectile_color, 4.0)
		draw_line(Vector2(-10, -31), Vector2(14, -45), projectile_color, 4.0)
		draw_circle(Vector2(0, -34), 17, Color(projectile_color.r, projectile_color.g, projectile_color.b, 0.18))
	else:
		draw_rect(Rect2(Vector2(-17, -39), Vector2(34, 9)), Color(0.12, 0.09, 0.07))
		draw_circle(Vector2(0, -35), 7, projectile_color)
	# Level pips.
	for i in range(level):
		draw_circle(Vector2(-12 + i * 12, 23), 3.5, Color(1.0, 0.86, 0.25))
