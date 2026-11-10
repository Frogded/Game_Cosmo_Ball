extends RigidBody2D

@export var max_pull_distance: float = 400.0
@export var power_multiplier: float = 2.0
var strokes_count: int = 0

var is_dragging = false
var drag_start_pos = Vector2.ZERO
var stop_threshold = 2.0

@onready var camera = $Camera2D
@onready var trajectory_line = $TrajectoryLine

var normal_zoom = Vector2(0.3, 0.3)
var max_speed_zoom = Vector2(0.1, 0.1)
var max_aim_zoom = Vector2(0.2, 0.2)
var zoom_speed = 5.0
var is_level_won: bool = false

@onready var camera_2d: Camera2D = $Camera2D # Укажи точное имя узла камеры, если оно другое

func _ready() -> void:
	if camera_2d:
		camera_2d.enabled = true
		camera_2d.make_current() # Принудительно делаем эту камеру активно
		
func _physics_process(delta):
	var target_zoom = normal_zoom
	
	if is_dragging:
		var current_mouse_pos = get_global_mouse_position()
		var pull_distance = current_mouse_pos.distance_to(drag_start_pos)
		var aim_factor = clamp(pull_distance / max_pull_distance, 0.0, 1.0)
		target_zoom = normal_zoom.lerp(max_aim_zoom, aim_factor)
		
	elif linear_velocity.length() > stop_threshold:
		var current_speed = linear_velocity.length()
		var speed_factor = clamp(current_speed / 800.0, 0.0, 1.0)
		target_zoom = normal_zoom.lerp(max_speed_zoom, speed_factor)

	camera.zoom = camera.zoom.lerp(target_zoom, zoom_speed * delta)


func _input(event):
	if is_level_won:
		return
	if linear_velocity.length() > stop_threshold:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			linear_velocity = Vector2.ZERO
			rotation = 0
			is_dragging = true
			drag_start_pos = get_global_mouse_position()
			
		elif is_dragging and not event.is_pressed():
			is_dragging = false
			var drag_end_pos = get_global_mouse_position()
			trajectory_line.hide_line()
			
			# Наш классический мощный удар
			var impulse_vector = (drag_start_pos - drag_end_pos).limit_length(max_pull_distance)
			apply_central_impulse(impulse_vector * power_multiplier)
			strokes_count += 1
			print("Сделан удар. Всего ударов: ", strokes_count)

	if event is InputEventMouseMotion and is_dragging:
		linear_velocity = Vector2.ZERO
		var pull_vector = get_global_mouse_position() - drag_start_pos
		var impulse_vector = -pull_vector
		trajectory_line.update_trajectory(global_position, impulse_vector, max_pull_distance, power_multiplier)
		
func stop_timer() -> void:
	var timer_node = $CanvasLayer/Timer # Замени TimerLabel на точное имя твоего узла таймера
	if timer_node:
		if timer_node.has_method("stop_timer"):
			timer_node.stop_timer()
		else:
			timer_node.hide()
			
func win_level() -> void:
	if is_level_won:
		return
	is_level_won = true
	
	freeze = true
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	
	if trajectory_line:
		trajectory_line.hide_line()
		
	print("Уровень пройден! Готовимся к переходу на следующий этап...")
	
	# Здесь можно запустить анимацию, сменить уровень через таймер или открыть меню:
	# await get_tree().create_timer(1.0).timeout
	# get_tree().change_scene_to_file("res://scenes/next_level.tscn")
