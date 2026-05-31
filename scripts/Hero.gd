extends Node2D
class_name Hero

var game: Node = null
var display_name: String = "Ben"
var max_hp: float = 320.0
var hp: float = 320.0
var attack_damage: float = 34.0
var attack_range: float = 145.0
var attack_rate: float = 0.72
var cooldown: float = 0.0
var destination: Vector2 = Vector2.ZERO
var move_speed: float = 145.0
var selected: bool = false
var slash_timer: float = 0.0
var ability_range: float = 205.0
var ability_damage: float = 76.0
var ability_cooldown_max: float = 14.0
var ability_cooldown: float = 0.0
var ability_flash_timer: float = 0.0
var last_ability_hits: int = 0

func setup(p_game: Node) -> void:
	game = p_game
	destination = global_position
	add_to_group("heroes")	
	queue_redraw()

func set_destination(pos: Vector2) -> void:
	destination = pos
	selected = true
	queue_redraw()

func _process(delta: float) -> void:
	_move(delta)
	cooldown = maxf(0.0, cooldown - delta)
	ability_cooldown = maxf(0.0, ability_cooldown - delta)
	if slash_timer > 0.0:
		slash_timer -= delta
	if ability_flash_timer > 0.0:
		ability_flash_timer -= delta
	if cooldown <= 0.0:
		var enemy: Node2D = _find_target()
		if enemy != null:
			_attack(enemy)
			cooldown = attack_rate
	queue_redraw()

func _move(delta: float) -> void:
	var to_destination: Vector2 = destination - global_position
	var distance: float = to_destination.length()
	if distance <= 3.0:
		return
	var step: float = minf(distance, move_speed * delta)
	global_position += to_destination.normalized() * step

func _find_target() -> Node2D:
	var best: Node2D = null
	var best_progress: float = -999999.0
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy: Node2D = candidate as Node2D
		if enemy == null or not is_instance_valid(enemy):
			continue
		var distance: float = global_position.distance_to(enemy.global_position)
		if distance > attack_range:
			continue
		var progress: float = 0.0
		if enemy.has_method("get_path_progress"):
			progress = float(enemy.get_path_progress())
		if progress > best_progress:
			best_progress = progress
			best = enemy
	return best

func _attack(enemy: Node2D) -> void:
	if game != null and game.has_method("spawn_projectile"):
		game.spawn_projectile(global_position, enemy, attack_damage, "hero", Color(0.20, 0.45, 1.0))
	elif enemy.has_method("take_damage"):
		enemy.take_damage(attack_damage, "hero")
	slash_timer = 0.18

func use_ability() -> bool:
	if ability_cooldown > 0.0:
		return false
	var hits: int = 0
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy: Node2D = candidate as Node2D
		if enemy == null or not is_instance_valid(enemy):
			continue
		if global_position.distance_to(enemy.global_position) <= ability_range and enemy.has_method("take_damage"):
			enemy.take_damage(ability_damage, "hero")
			hits += 1
	last_ability_hits = hits
	if hits <= 0:
		return false
	ability_cooldown = ability_cooldown_max
	ability_flash_timer = 0.55
	return true

func get_ability_seconds_left() -> int:
	return ceili(ability_cooldown)

func _draw() -> void:
	# Jemný ukazatel dosahu: Ben je aktivní bojová jednotka.
	draw_circle(Vector2.ZERO, attack_range, Color(0.20, 0.45, 1.0, 0.035))
	if selected:
		draw_circle(Vector2.ZERO, attack_range, Color(0.20, 0.45, 1.0, 0.10))
		draw_arc(Vector2.ZERO, attack_range, 0.0, TAU, 80, Color(0.20, 0.45, 1.0, 0.48), 2.0)
		draw_arc(Vector2.ZERO, ability_range, 0.0, TAU, 96, Color(1.0, 0.70, 0.20, 0.34), 2.0)
	if ability_flash_timer > 0.0:
		var pct_flash: float = clampf(ability_flash_timer / 0.55, 0.0, 1.0)
		draw_circle(Vector2.ZERO, ability_range, Color(1.0, 0.82, 0.25, 0.18 * pct_flash))
		draw_arc(Vector2.ZERO, ability_range, 0.0, TAU, 96, Color(1.0, 0.95, 0.55, 0.82 * pct_flash), 5.0)
	draw_circle(Vector2(4, 7), 24.0, Color(0, 0, 0, 0.20))
	# Dvouletý veselý kluk: hlava, vlasy, tričko a dupačky.
	draw_rect(Rect2(Vector2(-13, 1), Vector2(26, 28)), Color(0.20, 0.48, 1.0))
	draw_circle(Vector2(0, -16), 16.0, Color(1.0, 0.78, 0.56))
	draw_circle(Vector2(-5, -18), 2.1, Color(0.10, 0.08, 0.06))
	draw_circle(Vector2(5, -18), 2.1, Color(0.10, 0.08, 0.06))
	draw_arc(Vector2(0, -14), 7.5, 0.15, PI - 0.15, 18, Color(0.75, 0.22, 0.18), 2.0)
	for i in range(5):
		draw_line(Vector2(-11 + i * 5, -29), Vector2(-7 + i * 4, -36), Color(0.78, 0.48, 0.16), 3.0)
	draw_line(Vector2(-13, 10), Vector2(-28, 20), Color(1.0, 0.78, 0.56), 5.0)
	draw_line(Vector2(13, 10), Vector2(29, 20), Color(1.0, 0.78, 0.56), 5.0)
	draw_circle(Vector2(-18, 34), 6.0, Color(0.18, 0.18, 0.24))
	draw_circle(Vector2(18, 34), 6.0, Color(0.18, 0.18, 0.24))
	# Barevná kostka, kterou Ben hází.
	draw_rect(Rect2(Vector2(24, -8), Vector2(13, 13)), Color(1.0, 0.25, 0.25))
	draw_rect(Rect2(Vector2(27, -5), Vector2(7, 7)), Color(1.0, 0.78, 0.20))
	if slash_timer > 0.0:
		draw_arc(Vector2.ZERO, 38.0, -0.9, 0.8, 24, Color(1.0, 0.70, 0.20, 0.85), 5.0)
	var pct: float = clampf(hp / max_hp, 0.0, 1.0)
	draw_rect(Rect2(Vector2(-24, -48), Vector2(48, 5)), Color(0.12, 0.04, 0.04))
	draw_rect(Rect2(Vector2(-24, -48), Vector2(48.0 * pct, 5)), Color(0.24, 0.72, 0.22))
