extends Node2D

@onready var win_area: Area2D = $WinArea
@onready var main_sprite: Sprite2D = $Sprite2D

@export var level_timer: Control
@export var debris_scene: PackedScene
@export var results_menu_scene: PackedScene

var is_finished: bool = false
var level_start_time: float = 0.0 # Время начала уровня

func _ready() -> void:
	level_start_time = Time.get_ticks_msec() # Засекаем старт
	if win_area:
		win_area.body_entered.connect(_on_win_area_body_entered)

func _on_win_area_body_entered(body: Node2D) -> void:
	if is_finished:
		return
		
	if body.name == "Ball" or body.is_in_group("player_ball"):
		print("Это мяч! Проверяем его дочерние узлы...")
		
		# Выводим в консоль всех детей мяча, чтобы увидеть их реальные имена
		if body.has_method("stop_timer"):
			body.stop_timer()
		print("Победа! Мяч достиг планеты финиша!")
		
		# Считаем потраченное время в секундах
		
		# Сохраняем данные в GameManager
		if GameManager:
			if body.has_method("get") and "strokes_count" in body:
				GameManager.last_level_strokes = body.strokes_count
			else:
				GameManager.last_level_strokes = 1 # Защита, если переменная называется иначе
		
		_trigger_win_sequence.call_deferred(body)

func _trigger_win_sequence(body: Node2D) -> void:
	if win_area:
		win_area.monitoring = false

	if body.has_method("win_level"):
		body.win_level()
	else:
		body.freeze = true
		body.linear_velocity = Vector2.ZERO
	
	explode_planet()
	switch_to_overview_camera()
	
	get_tree().create_timer(2.0).timeout.connect(_show_results_menu)

func explode_planet() -> void:
	if main_sprite:
		main_sprite.visible = false
		
	if debris_scene:
		for i in range(6):
			var shard = debris_scene.instantiate() as RigidBody2D
			if shard:
				get_parent().add_child(shard)
				shard.global_position = global_position
				
				var random_angle = randf() * TAU
				var random_speed = randf_range(150, 300)
				var velocity_dir = Vector2(cos(random_angle), sin(random_angle))
				shard.linear_velocity = velocity_dir * random_speed
				
				if shard.has_method("apply_torque_impulse"):
					shard.apply_torque_impulse(randf_range(-500, 500))

func switch_to_overview_camera() -> void:
	var overview_camera = get_node_or_null("../LevelOverviewCamera")
	if overview_camera and overview_camera is Camera2D:
		overview_camera.make_current()
	else:
		print("Внимание: На сцене не найдена камера LevelOverviewCamera!")

func _show_results_menu() -> void:
	if results_menu_scene:
		var results_ui = results_menu_scene.instantiate()
		
		var canvas_layer = CanvasLayer.new()
		if results_ui is Control:
			results_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		
		canvas_layer.add_child(results_ui)
		
		var current_scene = get_tree().current_scene
		if current_scene:
			current_scene.add_child(canvas_layer)
		else:
			get_tree().root.add_child(canvas_layer)
	else:
		print("Ошибка: Не назначена сцена results_menu_scene!")
