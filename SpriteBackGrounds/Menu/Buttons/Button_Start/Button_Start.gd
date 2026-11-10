extends Button

# Укажите путь к вашему AnimationPlayer, если он называется иначе
@export var animation_player: AnimationPlayer
@export var Control_camera: Camera2D


func _ready() -> void:
	# Устанавливаем центр для масштабирования, если анимация меняет scale
	pivot_offset = size / 2

	# Подключаем сигналы кнопки на запуск нужных анимаций
	button_down.connect(_on_button_down)
	
	# Запускаем анимацию покоя при старте (если она есть)
	if animation_player.has_animation("normal"):
		animation_player.play("normal")
		
func _on_button_down() -> void:
	if animation_player.has_animation("pressed"):
		animation_player.play("pressed")
	await get_tree().create_timer(0.24).timeout
	#if first_level_scene:
		#get_tree().change_scene_to_file(first_level_scene)
	Control_camera.go_to_chapter_select()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		pivot_offset = size / 2
