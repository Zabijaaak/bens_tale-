extends Node2D

const EnemyScene := preload("res://scripts/Enemy.gd")
const TowerScene := preload("res://scripts/Tower.gd")
const ProjectileScene := preload("res://scripts/Projectile.gd")
const HeroScene := preload("res://scripts/Hero.gd")
const MUSIC_PATH: String = "res://assets/music_theme.wav"

var levels: Array = []
var current_level_index: int = 0
var gold: int = 145
var lives: int = 20
var selected_tower_type: String = "archer"
var selected_tower: Tower = null
var wave_running: bool = false
var wave_index: int = 0
var spawn_queue: Array = []
var spawn_timer: float = 0.0
var level_completed: bool = false
var game_started: bool = false
var placing_hero: bool = false

var enemy_layer: Node2D
var tower_layer: Node2D
var hero_layer: Node2D
var projectile_layer: Node2D
var ui_layer: CanvasLayer
var menu_layer: CanvasLayer
var info_label: Label
var level_description_label: Label
var hint_label: Label
var start_wave_button: Button
var next_level_button: Button
var restart_button: Button
var fullscreen_button: Button
var hero_button: Button
var hero_ability_button: Button
var tower_buttons: Dictionary = {}
var music_player: AudioStreamPlayer
var hero: Hero = null

var build_spots: Array = []
var path_points: Array[Vector2] = []
var message: String = "Vyber hračkovou obranu a klikni na barevný stavební kruh."
var message_time: float = 0.0

var tower_prices: Dictionary = {
	"archer": 55,
	"mage": 80,
	"cannon": 105,
	"storm": 120
}

func _ready() -> void:
	randomize()
	add_to_group("game_root")
	_setup_levels()
	_setup_layers()
	_setup_ui()
	_setup_menu()
	_setup_music()
	_show_menu()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F or event.keycode == KEY_F11:
			_toggle_fullscreen()

func _toggle_fullscreen() -> void:
	var current_mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	var is_fullscreen: bool = current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or current_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	_set_fullscreen_enabled(not is_fullscreen)

func _set_fullscreen_enabled(enabled: bool) -> void:
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		message = "Celá obrazovka zapnuta. Klávesou F ji můžeš vypnout."
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(Vector2i(1600, 900))
		message = "Celá obrazovka vypnuta."
	message_time = 3.0
	queue_redraw()

func _fullscreen_button_text() -> String:
	var current_mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	var is_fullscreen: bool = current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or current_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	return "Okno" if is_fullscreen else "Fullscreen"



func _setup_layers() -> void:
	enemy_layer = Node2D.new()
	enemy_layer.name = "Enemies"
	add_child(enemy_layer)
	tower_layer = Node2D.new()
	tower_layer.name = "Towers"
	add_child(tower_layer)
	hero_layer = Node2D.new()
	hero_layer.name = "Hero"
	add_child(hero_layer)
	projectile_layer = Node2D.new()
	projectile_layer.name = "Projectiles"
	add_child(projectile_layer)

func _setup_music() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "MenuAndBattleMusic"
	music_player.stream = load(MUSIC_PATH)
	music_player.volume_db = -15.0
	music_player.autoplay = true
	add_child(music_player)
	music_player.play()

func _setup_menu() -> void:
	menu_layer = CanvasLayer.new()
	menu_layer.name = "MainMenu"
	add_child(menu_layer)

	var sky: ColorRect = ColorRect.new()
	sky.color = Color(0.53, 0.84, 1.0, 1.0)
	sky.size = Vector2(2200, 1400)
	menu_layer.add_child(sky)

	var rainbow: HBoxContainer = HBoxContainer.new()
	rainbow.position = Vector2(0, 0)
	rainbow.custom_minimum_size = Vector2(2200, 110)
	rainbow.add_theme_constant_override("separation", 0)
	menu_layer.add_child(rainbow)
	var stripe_colors: Array[Color] = [
		Color(1.0, 0.37, 0.37, 0.95),
		Color(1.0, 0.74, 0.30, 0.95),
		Color(1.0, 0.95, 0.42, 0.95),
		Color(0.45, 0.86, 0.45, 0.95),
		Color(0.38, 0.72, 1.0, 0.95),
		Color(0.68, 0.50, 1.0, 0.95)
	]
	for stripe_color: Color in stripe_colors:
		var stripe: ColorRect = ColorRect.new()
		stripe.color = stripe_color
		stripe.custom_minimum_size = Vector2(214, 110)
		rainbow.add_child(stripe)

	var floor: ColorRect = ColorRect.new()
	floor.color = Color(1.0, 0.82, 0.45, 0.86)
	floor.position = Vector2(0, 575)
	floor.size = Vector2(2200, 145)
	menu_layer.add_child(floor)

	var panel: PanelContainer = PanelContainer.new()
	panel.position = Vector2(285, 105)
	panel.custom_minimum_size = Vector2(710, 500)
	var panel_style: StyleBoxFlat = StyleBoxFlat.new()
	panel_style.bg_color = Color(1.0, 0.98, 0.86, 0.95)
	panel_style.border_color = Color(1.0, 0.54, 0.20, 1.0)
	panel_style.border_width_left = 6
	panel_style.border_width_top = 6
	panel_style.border_width_right = 6
	panel_style.border_width_bottom = 6
	panel_style.corner_radius_top_left = 30
	panel_style.corner_radius_top_right = 30
	panel_style.corner_radius_bottom_left = 30
	panel_style.corner_radius_bottom_right = 30
	panel.add_theme_stylebox_override("panel", panel_style)
	menu_layer.add_child(panel)

	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var title: Label = Label.new()
	title.text = "Ben's Tale"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 50)
	title.add_theme_color_override("font_color", Color(0.14, 0.34, 0.82))
	box.add_child(title)

	var subtitle: Label = Label.new()
	subtitle.text = "Ben je dvouletý hrdina, který brání svůj hrací pokoj ve 3 levelech po 5 vlnách."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 19)
	subtitle.add_theme_color_override("font_color", Color(0.19, 0.21, 0.27))
	box.add_child(subtitle)

	var middle_row: HBoxContainer = HBoxContainer.new()
	middle_row.add_theme_constant_override("separation", 18)
	box.add_child(middle_row)

	var portrait_frame: PanelContainer = PanelContainer.new()
	portrait_frame.custom_minimum_size = Vector2(180, 170)
	var portrait_style: StyleBoxFlat = StyleBoxFlat.new()
	portrait_style.bg_color = Color(0.76, 0.94, 1.0, 1.0)
	portrait_style.border_color = Color(0.28, 0.62, 1.0, 1.0)
	portrait_style.border_width_left = 4
	portrait_style.border_width_top = 4
	portrait_style.border_width_right = 4
	portrait_style.border_width_bottom = 4
	portrait_style.corner_radius_top_left = 24
	portrait_style.corner_radius_top_right = 24
	portrait_style.corner_radius_bottom_left = 24
	portrait_style.corner_radius_bottom_right = 24
	portrait_frame.add_theme_stylebox_override("panel", portrait_style)
	middle_row.add_child(portrait_frame)

	var portrait_box: VBoxContainer = VBoxContainer.new()
	portrait_box.alignment = BoxContainer.ALIGNMENT_CENTER
	portrait_frame.add_child(portrait_box)
	if ResourceLoader.exists("res://assets/ben_photo.png"):
		var photo: TextureRect = TextureRect.new()
		photo.texture = load("res://assets/ben_photo.png")
		photo.custom_minimum_size = Vector2(150, 120)
		photo.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait_box.add_child(photo)
	else:
		var avatar: Label = Label.new()
		avatar.text = "😊"
		avatar.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		avatar.add_theme_font_size_override("font_size", 72)
		portrait_box.add_child(avatar)
	var ben_label: Label = Label.new()
	ben_label.text = "Ben, hrdina pokojíčku"
	ben_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ben_label.add_theme_font_size_override("font_size", 15)
	ben_label.add_theme_color_override("font_color", Color(0.20, 0.25, 0.42))
	portrait_box.add_child(ben_label)

	var instructions: Label = Label.new()
	instructions.custom_minimum_size = Vector2(465, 170)
	instructions.text = "Cíl: ubránit Benův hrací koutek před legračními nepořádníky. Stav hračkové obrany na barevné kruhy, spouštěj vlny, vylepšuj obranu a posílej Bena tam, kde je největší chaos.\n\nKaždý level má 5 vln a pátá vlna obsahuje jiného velkého bosse i skupinu pomocníků."
	instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instructions.add_theme_font_size_override("font_size", 17)
	instructions.add_theme_color_override("font_color", Color(0.18, 0.18, 0.22))
	middle_row.add_child(instructions)

	var start_button: Button = Button.new()
	start_button.text = "▶ Začít Benovo dobrodružství"
	start_button.custom_minimum_size = Vector2(340, 66)
	var button_style: StyleBoxFlat = StyleBoxFlat.new()
	button_style.bg_color = Color(0.32, 0.78, 0.35, 1.0)
	button_style.border_color = Color(0.14, 0.52, 0.18, 1.0)
	button_style.border_width_left = 4
	button_style.border_width_top = 4
	button_style.border_width_right = 4
	button_style.border_width_bottom = 4
	button_style.corner_radius_top_left = 18
	button_style.corner_radius_top_right = 18
	button_style.corner_radius_bottom_left = 18
	button_style.corner_radius_bottom_right = 18
	start_button.add_theme_stylebox_override("normal", button_style)
	start_button.add_theme_color_override("font_color", Color.WHITE)
	start_button.add_theme_font_size_override("font_size", 22)
	start_button.pressed.connect(_start_game)
	box.add_child(start_button)

	var menu_fullscreen_button: Button = Button.new()
	menu_fullscreen_button.text = "⛶ Celá obrazovka / okno"
	menu_fullscreen_button.custom_minimum_size = Vector2(300, 44)
	fullscreen_button.add_theme_font_size_override("font_size", 13)
	menu_fullscreen_button.pressed.connect(_toggle_fullscreen)
	box.add_child(menu_fullscreen_button)

	var fullscreen_hint: Label = Label.new()
	fullscreen_hint.text = "Tip: klávesou F přepneš celou obrazovku."
	fullscreen_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fullscreen_hint.add_theme_font_size_override("font_size", 15)
	fullscreen_hint.add_theme_color_override("font_color", Color(0.28, 0.28, 0.35))
	box.add_child(fullscreen_hint)


func _show_menu() -> void:
	game_started = false
	menu_layer.visible = true
	ui_layer.visible = false
	message = "Stiskni Začít hru."
	queue_redraw()

func _start_game() -> void:
	game_started = true
	menu_layer.visible = false
	ui_layer.visible = true
	load_level(0)

func _setup_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.name = "UI"
	add_child(ui_layer)

	var panel: PanelContainer = PanelContainer.new()
	panel.position = Vector2(16, 12)
	panel.custom_minimum_size = Vector2(1250, 64)
	ui_layer.add_child(panel)
	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	panel.add_child(hbox)

	info_label = Label.new()
	info_label.custom_minimum_size = Vector2(250, 52)
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.add_theme_font_size_override("font_size", 14)
	hbox.add_child(info_label)

	var archer: Button = _make_tower_button("archer", "Pastelky 55")
	var mage: Button = _make_tower_button("mage", "Bublifuk 80")
	var cannon: Button = _make_tower_button("cannon", "Polštář 105")
	var storm: Button = _make_tower_button("storm", "Duplo 120")
	hbox.add_child(archer)
	hbox.add_child(mage)
	hbox.add_child(cannon)
	hbox.add_child(storm)

	hero_button = Button.new()
	hero_button.text = "Přesun Bena"
	hero_button.toggle_mode = true
	hero_button.custom_minimum_size = Vector2(92, 52)
	hero_button.add_theme_font_size_override("font_size", 13)
	hero_button.pressed.connect(_toggle_hero_placement)
	hbox.add_child(hero_button)

	hero_ability_button = Button.new()
	hero_ability_button.text = "Výskok"
	hero_ability_button.custom_minimum_size = Vector2(100, 52)
	hero_ability_button.add_theme_font_size_override("font_size", 13)
	hero_ability_button.pressed.connect(_use_hero_ability)
	hbox.add_child(hero_ability_button)

	start_wave_button = Button.new()
	start_wave_button.text = "Vlna"
	start_wave_button.custom_minimum_size = Vector2(104, 52)
	start_wave_button.add_theme_font_size_override("font_size", 13)
	start_wave_button.pressed.connect(start_next_wave)
	hbox.add_child(start_wave_button)

	next_level_button = Button.new()
	next_level_button.text = "Další"
	next_level_button.custom_minimum_size = Vector2(92, 52)
	next_level_button.add_theme_font_size_override("font_size", 13)
	next_level_button.pressed.connect(_go_next_level)
	hbox.add_child(next_level_button)

	fullscreen_button = Button.new()
	fullscreen_button.text = "Fullscreen"
	fullscreen_button.custom_minimum_size = Vector2(104, 52)
	fullscreen_button.pressed.connect(_toggle_fullscreen)
	hbox.add_child(fullscreen_button)

	restart_button = Button.new()
	restart_button.text = "Restart"
	restart_button.custom_minimum_size = Vector2(102, 52)
	restart_button.add_theme_font_size_override("font_size", 13)
	restart_button.pressed.connect(_restart_level)
	hbox.add_child(restart_button)


	var level_panel: PanelContainer = PanelContainer.new()
	level_panel.position = Vector2(22, 84)
	level_panel.custom_minimum_size = Vector2(600, 54)
	ui_layer.add_child(level_panel)

	level_description_label = Label.new()
	level_description_label.custom_minimum_size = Vector2(580, 42)
	level_description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	level_description_label.add_theme_font_size_override("font_size", 14)
	level_panel.add_child(level_description_label)

	hint_label = Label.new()
	hint_label.position = Vector2(22, 680)
	hint_label.custom_minimum_size = Vector2(1240, 36)
	hint_label.add_theme_font_size_override("font_size", 18)
	ui_layer.add_child(hint_label)

func _make_tower_button(t_type: String, text: String) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.toggle_mode = true
	button.button_pressed = t_type == selected_tower_type
	button.custom_minimum_size = Vector2(92, 52)
	button.add_theme_font_size_override("font_size", 13)
	button.pressed.connect(func(): _select_tower_type(t_type))
	tower_buttons[t_type] = button
	return button

func _setup_levels() -> void:
	levels = [
		_level("1. Koberec plný drobků", "První pokojová mapa, kde Ben zastaví velkého Medvídka Mruňku a jeho nepořádnický doprovod", 115, 11,
			[Vector2(-40, 360), Vector2(185, 360), Vector2(280, 250), Vector2(450, 250), Vector2(560, 420), Vector2(790, 420), Vector2(900, 300), Vector2(1120, 300), Vector2(1320, 380)],
			[Vector2(210, 455), Vector2(330, 155), Vector2(485, 345), Vector2(635, 510), Vector2(785, 325), Vector2(955, 205)],
			[
				[{"type":"crumb", "count":12, "gap":0.48}],
				[{"type":"crumb", "count":11, "gap":0.42}, {"type":"sock", "count":5, "gap":0.75}],
				[{"type":"bubble", "count":6, "gap":0.46}, {"type":"sock", "count":7, "gap":0.64}],
				[{"type":"pillow", "count":4, "gap":0.95}, {"type":"crumb", "count":16, "gap":0.30}],
				[{"type":"crumb", "count":8, "gap":0.26}, {"type":"sock", "count":4, "gap":0.56}, {"type":"teddy_boss", "count":1, "gap":1.0}]
			]),
		_level("2. Koupelnové bubliny", "Rychlejší bubliny a ponožky, na konci přijde Vysavačový drak se svou podporou", 125, 10,
			[Vector2(-40, 150), Vector2(170, 150), Vector2(260, 555), Vector2(420, 555), Vector2(490, 210), Vector2(690, 210), Vector2(760, 560), Vector2(945, 560), Vector2(1040, 250), Vector2(1320, 250)],
			[Vector2(185, 265), Vector2(335, 460), Vector2(410, 185), Vector2(570, 315), Vector2(705, 120), Vector2(815, 450), Vector2(1080, 350)],
			[
				[{"type":"crumb", "count":14, "gap":0.36}, {"type":"bubble", "count":4, "gap":0.55}],
				[{"type":"bubble", "count":10, "gap":0.38}, {"type":"sock", "count":7, "gap":0.58}],
				[{"type":"pillow", "count":5, "gap":0.78}, {"type":"crumb", "count":18, "gap":0.25}],
				[{"type":"sock", "count":13, "gap":0.42}, {"type":"bubble", "count":10, "gap":0.32}],
				[{"type":"bubble", "count":10, "gap":0.24}, {"type":"sock", "count":6, "gap":0.48}, {"type":"vacuum_boss", "count":1, "gap":1.0}]
			]),
		_level("3. Večerní pokojíček", "Finální mix nepořádníků, posledním bossem je Mračoun Uspávač a silná finální vlna", 135, 9,
			[Vector2(-40, 600), Vector2(140, 600), Vector2(210, 170), Vector2(390, 170), Vector2(465, 610), Vector2(640, 610), Vector2(705, 150), Vector2(900, 150), Vector2(980, 510), Vector2(1170, 510), Vector2(1320, 360)],
			[Vector2(135, 455), Vector2(285, 265), Vector2(380, 85), Vector2(505, 430), Vector2(615, 520), Vector2(735, 295), Vector2(865, 245), Vector2(985, 390)],
			[
				[{"type":"sock", "count":12, "gap":0.45}, {"type":"bubble", "count":6, "gap":0.36}],
				[{"type":"crumb", "count":22, "gap":0.22}, {"type":"pillow", "count":5, "gap":0.72}],
				[{"type":"pillow", "count":7, "gap":0.66}, {"type":"sock", "count":12, "gap":0.38}],
				[{"type":"bubble", "count":16, "gap":0.25}, {"type":"sock", "count":16, "gap":0.34}, {"type":"pillow", "count":4, "gap":0.62}],
				[{"type":"sock", "count":8, "gap":0.32}, {"type":"bubble", "count":10, "gap":0.24}, {"type":"pillow", "count":4, "gap":0.60}, {"type":"cloud_boss", "count":1, "gap":1.0}]
			]),
	]

func _level(p_name: String, p_subtitle: String, p_gold: int, p_lives: int, p_path: Array, p_spots: Array, p_waves: Array) -> Dictionary:
	return {
		"name": p_name,
		"subtitle": p_subtitle,
		"start_gold": p_gold,
		"lives": p_lives,
		"path": p_path,
		"spots": p_spots,
		"waves": p_waves
	}

func load_level(index: int) -> void:
	current_level_index = index
	var level: Dictionary = levels[current_level_index]
	gold = int(level["start_gold"])
	lives = int(level["lives"])
	wave_index = 0
	wave_running = false
	spawn_queue.clear()
	level_completed = false
	selected_tower = null
	placing_hero = false
	if hero_button != null:
		hero_button.button_pressed = false
	message = "Vyber hračkovou obranu a klikni na stavební kruh. Bena přesouvej do slabých míst a tlačítkem Benova schopnost spusť Veselý výskok."
	path_points.assign(level["path"])
	build_spots.clear()
	var spots: Array = level["spots"]
	for spot_value in spots:
		var spot_position: Vector2 = spot_value
		build_spots.append({"pos": spot_position, "tower": null})
	_clear_children(enemy_layer)
	_clear_children(tower_layer)
	_clear_children(hero_layer)
	_clear_children(projectile_layer)
	_spawn_hero()
	_update_ui()
	queue_redraw()

func _spawn_hero() -> void:
	hero = HeroScene.new()
	hero_layer.add_child(hero)
	var start_position: Vector2 = Vector2(145, 430)
	if path_points.size() > 1:
		start_position = path_points[1] + Vector2(0, 82)
	hero.global_position = start_position
	hero.setup(self)

func _clear_children(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()

func _process(delta: float) -> void:
	if not game_started:
		queue_redraw()
		return
	if message_time > 0.0:
		message_time -= delta
	_process_spawning(delta)
	_check_level_complete()
	_update_ui()
	queue_redraw()

func _process_spawning(delta: float) -> void:
	if not wave_running:
		return
	if spawn_queue.is_empty():
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		var item: Dictionary = spawn_queue.pop_front()
		_spawn_enemy(str(item["type"]))
		spawn_timer = float(item["gap"])

func start_next_wave() -> void:
	if wave_running or level_completed or not game_started:
		return
	var level: Dictionary = levels[current_level_index]
	var waves: Array = level["waves"]
	if wave_index >= waves.size():
		return
	spawn_queue.clear()
	var groups: Array = waves[wave_index]
	for group_value in groups:
		var group: Dictionary = group_value
		for _i in range(int(group["count"])):
			spawn_queue.append({"type": group["type"], "gap": group["gap"]})
	wave_index += 1
	wave_running = true
	spawn_timer = 0.15
	message = "Vlna postupuje. Kombinuj pastelky, bubliny, polštáře, Duplo věž a Benův Veselý výskok."
	message_time = 3.0

func _spawn_enemy(enemy_type: String) -> void:
	var enemy: Enemy = EnemyScene.new()
	enemy_layer.add_child(enemy)
	enemy.setup(enemy_type, path_points, self)

func spawn_projectile(start_pos: Vector2, target: Node2D, damage: float, effect: String, color: Color) -> void:
	var projectile: Projectile = ProjectileScene.new()
	projectile_layer.add_child(projectile)
	projectile.global_position = start_pos
	projectile.setup(target, damage, effect, color)

func apply_area_damage(center: Vector2, damage: float, radius: float, excluded: Node2D = null) -> void:
	for candidate in get_tree().get_nodes_in_group("enemies"):
		var enemy: Node2D = candidate as Node2D
		if enemy == null or not is_instance_valid(enemy) or enemy == excluded:
			continue
		if center.distance_to(enemy.global_position) <= radius and enemy.has_method("take_damage"):
			enemy.take_damage(damage, "")

func enemy_killed(_enemy: Enemy, reward: int) -> void:
	gold += reward

func enemy_reached_playroom(_enemy: Enemy, damage: int) -> void:
	lives -= damage
	if lives <= 0:
		lives = 0
		wave_running = false
		message = "Hrací koutek je zaplaven nepořádkem. Restartuj level a zkus jiné rozmístění obrany."
		message_time = 9999.0

func _check_level_complete() -> void:
	if lives <= 0:
		return
	if wave_running and spawn_queue.is_empty() and enemy_layer.get_child_count() == 0:
		wave_running = false
		var level: Dictionary = levels[current_level_index]
		var waves: Array = level["waves"]
		if wave_index >= waves.size():
			level_completed = true
			gold += 25
			if current_level_index >= levels.size() - 1:
				message = "Vítězství! Ben uklidil všechny 3 levely a porazil tři legrační bossy."
			else:
				message = "Level uklizen. Pokračuj do další části pokojíčku."
			message_time = 9999.0
		else:
			gold += 18
			message = "Vlna odražena. Získáváš bonus 18 kostek na přípravu."
			message_time = 4.0

func _unhandled_input(event: InputEvent) -> void:
	if not game_started:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos: Vector2 = get_global_mouse_position()
		_handle_click(mouse_pos)

func _handle_click(pos: Vector2) -> void:
	if lives <= 0:
		return
	if placing_hero:
		_move_hero_to(pos)
		return
	for tower_value in tower_layer.get_children():
		var tower: Tower = tower_value as Tower
		if tower != null and tower.global_position.distance_to(pos) < 38.0:
			_select_tower(tower)
			_try_upgrade_tower(tower)
			return
	for spot_value in build_spots:
		var spot: Dictionary = spot_value
		var spot_pos: Vector2 = spot["pos"]
		if spot_pos.distance_to(pos) < 34.0:
			if spot["tower"] == null:
				_build_tower(spot)
			else:
				var existing_tower: Tower = spot["tower"] as Tower
				_select_tower(existing_tower)
			return
	_select_tower(null)

func _move_hero_to(pos: Vector2) -> void:
	if hero == null or not is_instance_valid(hero):
		return
	var clamped_pos: Vector2 = Vector2(clampf(pos.x, 40.0, 1240.0), clampf(pos.y, 120.0, 650.0))
	hero.set_destination(clamped_pos)
	placing_hero = false
	hero_button.button_pressed = false
	message = "Ben se přesouvá. Automaticky hází barevné kostky na nejpokročilejšího nepořádníka v dosahu."
	message_time = 3.0

func _build_tower(spot: Dictionary) -> void:
	var price: int = int(tower_prices[selected_tower_type])
	if gold < price:
		message = "Nemáš dost kostek pro vybranou obranu."
		message_time = 2.5
		return
	gold -= price
	var tower: Tower = TowerScene.new()
	tower_layer.add_child(tower)
	var spot_pos: Vector2 = spot["pos"]
	tower.global_position = spot_pos
	tower.setup(selected_tower_type, self)
	spot["tower"] = tower
	_select_tower(tower)
	message = "Postaveno: %s. Klikni znovu pro vylepšení." % tower.display_name
	message_time = 3.0

func _try_upgrade_tower(tower: Tower) -> void:
	if not tower.can_upgrade():
		message = "Tato obrana už má maximální úroveň."
		message_time = 2.5
		return
	if gold < tower.upgrade_cost:
		message = "Vylepšení stojí %d kostek." % tower.upgrade_cost
		message_time = 2.5
		return
	gold -= tower.upgrade_cost
	tower.upgrade()
	message = "Obrana vylepšena na úroveň %d." % tower.level
	message_time = 2.5

func _select_tower(tower: Tower) -> void:
	if selected_tower != null and is_instance_valid(selected_tower):
		selected_tower.selected = false
	selected_tower = tower
	if selected_tower != null:
		selected_tower.selected = true

func _select_tower_type(t_type: String) -> void:
	selected_tower_type = t_type
	placing_hero = false
	if hero_button != null:
		hero_button.button_pressed = false
	for key in tower_buttons.keys():
		var button: Button = tower_buttons[key]
		button.button_pressed = key == selected_tower_type
	message = "Vybráno: %s. Klikni na volný barevný kruh." % _tower_label(t_type)
	message_time = 2.5

func _toggle_hero_placement() -> void:
	placing_hero = hero_button.button_pressed
	for key in tower_buttons.keys():
		var button: Button = tower_buttons[key]
		button.button_pressed = key == selected_tower_type and not placing_hero
	if hero != null and is_instance_valid(hero):
		hero.selected = placing_hero
	message = "Klikni na místo, kam má Ben doběhnout." if placing_hero else "Přesun Bena zrušen."
	message_time = 3.0

func _use_hero_ability() -> void:
	if hero == null or not is_instance_valid(hero):
		message = "Ben není připraven."
		message_time = 2.5
		return
	if hero.ability_cooldown > 0.0:
		message = "Benova schopnost bude připravena za %d s." % hero.get_ability_seconds_left()
		message_time = 2.5
		return
	var used: bool = hero.use_ability()
	if used:
		message = "Veselý výskok zasáhl %d nepořádníků v okolí Bena." % hero.last_ability_hits
		message_time = 3.0
	else:
		message = "V dosahu Bena není žádný nepořádník. Přesuň ho blíž k cestě."
		message_time = 3.0

func _tower_label(t_type: String) -> String:
	match t_type:
		"archer": return "Pastelková věž"
		"mage": return "Bublifuková věž"
		"cannon": return "Polštářový kanón"
		"storm": return "Duplo maják"
	return "Obrana"

func _go_next_level() -> void:
	if not level_completed:
		return
	if current_level_index < levels.size() - 1:
		load_level(current_level_index + 1)
	else:
		_show_menu()

func _restart_level() -> void:
	load_level(current_level_index)

func _update_ui() -> void:
	if not game_started:
		return
	var level: Dictionary = levels[current_level_index]
	var waves: Array = level["waves"]
	var wave_number: int = mini(wave_index, waves.size())
	var wave_text: String = "%d/%d" % [wave_number, waves.size()]
	if wave_running:
		wave_text = "%d/%d běží" % [wave_index, waves.size()]
	info_label.text = "Kostky: %d\nSrdíčka: %d   Vlna: %s" % [gold, lives, wave_text]
	if level_description_label != null:
		level_description_label.text = "%s — %s" % [level["name"], level["subtitle"]]
	start_wave_button.disabled = wave_running or level_completed or lives <= 0
	if hero_ability_button != null:
		var ability_wait: int = 0
		if hero != null and is_instance_valid(hero):
			ability_wait = hero.get_ability_seconds_left()
		hero_ability_button.disabled = hero == null or not is_instance_valid(hero) or lives <= 0 or ability_wait > 0
		hero_ability_button.text = "Výskok" if ability_wait <= 0 else "Čekej\n%d s" % ability_wait
	next_level_button.visible = level_completed
	next_level_button.text = "Menu" if current_level_index == levels.size() - 1 else "Další\nlevel"
	var selected_info: String = ""
	if selected_tower != null and is_instance_valid(selected_tower):
		selected_info = " | Vybraná obrana: %s L%d, dmg %.0f, dosah %.0f, vylepšení %s" % [selected_tower.display_name, selected_tower.level, selected_tower.damage, selected_tower.range, ("MAX" if not selected_tower.can_upgrade() else str(selected_tower.upgrade_cost) + " kostek")]
	elif hero != null and is_instance_valid(hero):
		if hero.selected:
			selected_info = " | Ben: %s, dmg %.0f, dosah %.0f, schopnost %.0f síla / %.0f dosah" % [hero.display_name, hero.attack_damage, hero.attack_range, hero.ability_damage, hero.ability_range]
	hint_label.text = message + selected_info + " | F = celá obrazovka"

func _draw() -> void:
	_draw_background()
	if game_started and path_points.size() > 1:
		_draw_path()
		_draw_build_spots()
		_draw_toybox()
	else:
		_draw_menu_background_details()

func _draw_background() -> void:
	var rect: Rect2 = Rect2(Vector2.ZERO, get_viewport_rect().size)
	var base: Color = Color(0.64, 0.86, 0.98)
	var theme_index: int = current_level_index % 3
	if theme_index == 1:
		base = Color(0.76, 0.92, 0.90)
	elif theme_index == 2:
		base = Color(0.86, 0.82, 0.96)
	draw_rect(rect, base)
	for i in range(44):
		var x: float = float((i * 113 + current_level_index * 47) % 1280)
		var y: float = float(130 + ((i * 71 + current_level_index * 89) % 520))
		var r: float = float(14 + (i * 7) % 26)
		draw_circle(Vector2(x, y), r, Color(1.0, 1.0, 1.0, 0.20))
		draw_arc(Vector2(x, y), r + 2.0, 0.0, TAU, 32, Color(1.0, 0.94, 0.62, 0.18), 2.0)
	# měkký koberec / podlaha
	draw_rect(Rect2(Vector2(0, 590), Vector2(1280, 130)), Color(0.95, 0.78, 0.46, 0.52))
	draw_rect(Rect2(Vector2(0, 0), Vector2(1280, 112)), Color(0.25, 0.36, 0.54, 0.28))

func _draw_menu_background_details() -> void:
	# Jednoduchá dětská výzdoba: kostky, míče a sluníčko.
	for i in range(13):
		var x: float = float(80 + i * 95)
		var y: float = float(610 - ((i * 43) % 95))
		draw_rect(Rect2(Vector2(x - 24, y - 24), Vector2(48, 48)), Color(0.95, 0.48 + float(i % 3) * 0.12, 0.30 + float(i % 4) * 0.08, 0.82))
		draw_circle(Vector2(x, y), 8.0, Color(1.0, 1.0, 1.0, 0.70))
	var sun_pos: Vector2 = Vector2(1080, 125)
	draw_circle(sun_pos, 48.0, Color(1.0, 0.86, 0.22, 0.92))
	for i in range(12):
		var angle: float = TAU * float(i) / 12.0
		draw_line(sun_pos + Vector2(cos(angle), sin(angle)) * 60.0, sun_pos + Vector2(cos(angle), sin(angle)) * 82.0, Color(1.0, 0.86, 0.22, 0.65), 5.0)

func _draw_path() -> void:
	if path_points.size() < 2:
		return
	for i in range(path_points.size() - 1):
		var a: Vector2 = path_points[i]
		var b: Vector2 = path_points[i + 1]
		draw_line(a, b, Color(0.58, 0.38, 0.22, 0.30), 58.0)
		draw_line(a, b, Color(0.98, 0.70, 0.42), 42.0)
		draw_line(a, b, Color(1.0, 0.93, 0.68), 8.0)
	for p in path_points:
		draw_circle(p, 22.0, Color(0.98, 0.70, 0.42))

func _draw_build_spots() -> void:
	for spot_value in build_spots:
		var spot: Dictionary = spot_value
		var pos: Vector2 = spot["pos"]
		var tower_node: Node = spot["tower"] as Node
		var occupied: bool = tower_node != null and is_instance_valid(tower_node)
		var fill: Color = Color(0.55, 0.85, 0.60, 0.72) if not occupied else Color(0.10, 0.10, 0.10, 0.12)
		draw_circle(pos, 34, Color(0, 0, 0, 0.24))
		draw_circle(pos, 29, fill)
		draw_arc(pos, 30, 0.0, TAU, 64, Color(1.0, 0.50, 0.22, 0.80), 3.0)
		if not occupied:
			draw_line(pos + Vector2(-12, 0), pos + Vector2(12, 0), Color(1.0, 0.50, 0.22), 3.0)
			draw_line(pos + Vector2(0, -12), pos + Vector2(0, 12), Color(1.0, 0.50, 0.22), 3.0)

func _draw_toybox() -> void:
	var end_pos: Vector2 = path_points[path_points.size() - 1]
	var toybox_pos: Vector2 = Vector2(1210, end_pos.y - 12)
	draw_circle(toybox_pos + Vector2(8, 10), 62, Color(0, 0, 0, 0.16))
	draw_rect(Rect2(toybox_pos + Vector2(-58, -20), Vector2(116, 72)), Color(0.95, 0.38, 0.30))
	draw_rect(Rect2(toybox_pos + Vector2(-66, -42), Vector2(132, 26)), Color(1.0, 0.72, 0.28))
	draw_rect(Rect2(toybox_pos + Vector2(-45, -8), Vector2(90, 45)), Color(1.0, 0.52, 0.38))
	draw_circle(toybox_pos + Vector2(-28, -54), 20.0, Color(0.30, 0.70, 1.0))
	draw_circle(toybox_pos + Vector2(22, -57), 18.0, Color(0.56, 0.85, 0.38))
	draw_line(toybox_pos + Vector2(-34, 16), toybox_pos + Vector2(34, 16), Color(1.0, 0.92, 0.72), 5.0)
	draw_string(ThemeDB.fallback_font, toybox_pos + Vector2(-32, 6), "BEN", HORIZONTAL_ALIGNMENT_LEFT, 80.0, 24, Color(0.45, 0.16, 0.12))

