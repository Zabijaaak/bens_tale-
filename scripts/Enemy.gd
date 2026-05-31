extends Node2D
class_name Enemy

var game: Node = null
var path_points: Array[Vector2] = []
var enemy_type: String = "sock"
var max_hp: float = 60.0
var hp: float = 60.0
var speed: float = 70.0
var reward: int = 8
var base_damage: int = 1
var segment_index: int = 0
var radius: float = 17.0
var body_color: Color = Color(0.45, 0.62, 0.28)
var accent_color: Color = Color(0.16, 0.18, 0.12)
var slowed_until: float = 0.0
var poison_ticks: int = 0
var poison_timer: float = 0.0
var alive: bool = true

func setup(p_type: String, p_path: Array, p_game: Node) -> void:
	enemy_type = p_type
	path_points.assign(p_path)
	game = p_game
	segment_index = 0
	if path_points.size() > 0:
		global_position = path_points[0]
	match enemy_type:
		"crumb":
			max_hp = 48.0; speed = 112.0; reward = 5; base_damage = 1; radius = 14.0
			body_color = Color(0.75, 0.48, 0.22); accent_color = Color(1.0, 0.86, 0.42)
		"sock":
			max_hp = 105.0; speed = 76.0; reward = 9; base_damage = 1; radius = 18.0
			body_color = Color(0.88, 0.28, 0.46); accent_color = Color(1.0, 0.82, 0.90)
		"pillow":
			max_hp = 240.0; speed = 45.0; reward = 17; base_damage = 2; radius = 24.0
			body_color = Color(0.95, 0.86, 0.70); accent_color = Color(0.72, 0.48, 0.32)
		"bubble":
			max_hp = 82.0; speed = 142.0; reward = 12; base_damage = 2; radius = 16.0
			body_color = Color(0.70, 0.90, 1.0, 0.78); accent_color = Color(0.38, 0.72, 1.0)
		"teddy_boss":
			max_hp = 850.0; speed = 36.0; reward = 65; base_damage = 5; radius = 34.0
			body_color = Color(0.64, 0.42, 0.24); accent_color = Color(0.95, 0.72, 0.45)
		"vacuum_boss":
			max_hp = 1050.0; speed = 48.0; reward = 80; base_damage = 6; radius = 35.0
			body_color = Color(0.42, 0.46, 0.52); accent_color = Color(0.95, 0.20, 0.22)
		"cloud_boss":
			max_hp = 1450.0; speed = 32.0; reward = 95; base_damage = 8; radius = 38.0
			body_color = Color(0.65, 0.65, 0.88); accent_color = Color(0.34, 0.30, 0.62)
	hp = max_hp
	add_to_group("enemies")
	queue_redraw()

func _process(delta: float) -> void:
	if not alive:
		return
	_apply_poison(delta)
	_move(delta)
	queue_redraw()

func _move(delta: float) -> void:
	if path_points.size() < 2:
		return
	var current_speed: float = speed
	if Time.get_ticks_msec() < slowed_until:
		current_speed *= 0.55
	var remaining: float = current_speed * delta
	while remaining > 0.0 and segment_index < path_points.size() - 1:
		var target: Vector2 = path_points[segment_index + 1]
		var to_target: Vector2 = target - global_position
		var distance: float = to_target.length()
		if distance <= remaining:
			global_position = target
			remaining -= distance
			segment_index += 1
		else:
			global_position += to_target.normalized() * remaining
			remaining = 0.0
	if segment_index >= path_points.size() - 1:
		alive = false
		if game != null and game.has_method("enemy_reached_playroom"):
			game.enemy_reached_playroom(self, base_damage)
		queue_free()

func take_damage(amount: float, effect: String = "") -> void:
	if not alive:
		return
	hp -= amount
	if effect == "slow":
		slowed_until = Time.get_ticks_msec() + 1200
	elif effect == "poison":
		poison_ticks = max(poison_ticks, 4)
		poison_timer = 0.35
	elif effect == "hero":
		slowed_until = max(slowed_until, Time.get_ticks_msec() + 260)
	if hp <= 0.0:
		alive = false
		if game != null and game.has_method("enemy_killed"):
			game.enemy_killed(self, reward)
		queue_free()

func _apply_poison(delta: float) -> void:
	if poison_ticks <= 0:
		return
	poison_timer -= delta
	if poison_timer <= 0.0:
		poison_timer = 0.55
		poison_ticks -= 1
		hp -= 5.0
		if hp <= 0.0:
			alive = false
			if game != null and game.has_method("enemy_killed"):
				game.enemy_killed(self, reward)
			queue_free()

func get_path_progress() -> float:
	
	if path_points.size() < 2:
		return 0.0
	var next_index: int = mini(segment_index + 1, path_points.size() - 1)
	var segment_length: float = maxf(1.0, path_points[segment_index].distance_to(path_points[next_index]))
	var traveled: float = path_points[segment_index].distance_to(global_position) / segment_length
	return float(segment_index) + traveled

func _draw() -> void:
	# Playful enemies: crumbs, socks, pillows, bubbles and toy-like bosses.
	draw_circle(Vector2(3, 5), radius * 0.92, Color(0, 0, 0, 0.20))
	if enemy_type in ["teddy_boss", "vacuum_boss", "cloud_boss"]:
		draw_circle(Vector2(0, 2), radius * 1.12, Color(1.0, 1.0, 1.0, 0.20))
	if enemy_type == "sock":
		draw_rect(Rect2(Vector2(-radius * 0.75, -radius * 0.55), Vector2(radius * 1.5, radius * 1.4)), body_color)
		draw_rect(Rect2(Vector2(-radius * 0.55, radius * 0.35), Vector2(radius * 1.1, radius * 0.35)), accent_color)
	elif enemy_type == "pillow":
		draw_rect(Rect2(Vector2(-radius, -radius * 0.65), Vector2(radius * 2.0, radius * 1.3)), body_color)
		draw_arc(Vector2.ZERO, radius * 0.8, 0.0, TAU, 32, accent_color, 3.0)
	elif enemy_type == "bubble":
		draw_circle(Vector2.ZERO, radius, body_color)
		draw_circle(Vector2(-radius * 0.32, -radius * 0.32), radius * 0.28, Color(1.0, 1.0, 1.0, 0.55))
	elif enemy_type == "vacuum_boss":
		draw_rect(Rect2(Vector2(-radius, -radius * 0.55), Vector2(radius * 2.0, radius * 1.1)), body_color)
		draw_circle(Vector2(-radius * 0.55, radius * 0.55), radius * 0.22, Color(0.12, 0.12, 0.14))
		draw_circle(Vector2(radius * 0.55, radius * 0.55), radius * 0.22, Color(0.12, 0.12, 0.14))
		draw_line(Vector2(radius * 0.9, -radius * 0.2), Vector2(radius * 1.35, -radius * 0.7), accent_color, 6.0)
	elif enemy_type == "cloud_boss":
		draw_circle(Vector2(-radius * 0.35, 0), radius * 0.72, body_color)
		draw_circle(Vector2(radius * 0.25, -radius * 0.12), radius * 0.82, body_color)
		draw_circle(Vector2(radius * 0.65, radius * 0.12), radius * 0.55, body_color)
	elif enemy_type == "teddy_boss":
		draw_circle(Vector2.ZERO, radius, body_color)
		draw_circle(Vector2(-radius * 0.68, -radius * 0.68), radius * 0.36, body_color)
		draw_circle(Vector2(radius * 0.68, -radius * 0.68), radius * 0.36, body_color)
		draw_circle(Vector2(0, radius * 0.16), radius * 0.36, accent_color)
	else:
		draw_circle(Vector2.ZERO, radius, body_color)
	# Funny face.
	draw_circle(Vector2(-radius * 0.28, -radius * 0.15), radius * 0.10, Color(0.10, 0.08, 0.06))
	draw_circle(Vector2(radius * 0.28, -radius * 0.15), radius * 0.10, Color(0.10, 0.08, 0.06))
	draw_arc(Vector2(0, radius * 0.05), radius * 0.36, 0.1, PI - 0.1, 18, accent_color, 2.5)
	var pct: float = clampf(hp / max_hp, 0.0, 1.0)
	var bar_w: float = radius * 2.2
	draw_rect(Rect2(Vector2(-bar_w / 2.0, -radius - 14.0), Vector2(bar_w, 5)), Color(0.12, 0.04, 0.04))
	draw_rect(Rect2(Vector2(-bar_w / 2.0, -radius - 14.0), Vector2(bar_w * pct, 5)), Color(0.77, 0.18, 0.12))
