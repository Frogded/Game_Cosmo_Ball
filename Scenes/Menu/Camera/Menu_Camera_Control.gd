extends Camera2D

# Позиции экранов (можно настроить под ваши координаты узлов в Инспекторе)
@export var main_menu_pos: Vector2 = Vector2(576, 325)
@export var chapter_select_pos: Vector2 = Vector2(576, 1920) # Сдвиг вправо на один экран

# Длительность и тип сглаживания перемещения камеры
@export var transition_duration: float = 0.8
@export var transition_type: Tween.TransitionType = Tween.TRANS_CUBIC
@export var ease_type: Tween.EaseType = Tween.EASE_IN_OUT

var is_animating: bool = false

func _ready() -> void:
	# Ставим камеру в начальное положение
	global_position = main_menu_pos

# Метод перехода к выбору глав
func go_to_chapter_select() -> void:
	move_camera_to(chapter_select_pos)

# Метод возврата в главное меню (кнопка "Назад")
func go_to_main_menu() -> void:
	move_camera_to(main_menu_pos)

func move_camera_to(target_position: Vector2) -> void:
	if is_animating:
		return
		
	is_animating = true
	
	# Создаем плавную анимацию через Tween
	var tween = create_tween()
	tween.set_trans(transition_type)
	tween.set_ease(ease_type)
	
	# Анимируем перемещение камеры к целевым координатам
	tween.tween_property(self, "global_position", target_position, transition_duration)
	
	await tween.finished
	is_animating = false
