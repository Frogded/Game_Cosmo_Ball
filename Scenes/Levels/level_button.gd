extends PanelContainer
class_name LevelButton

signal level_selected(level_index: int)

@export var level_index: int = 1
@export var is_unlocked: bool = true
@export var stars_earned: int = 0  # От 0 до 3

@onready var stars_label: Label = $VBoxContainer/StarsLabel
@onready var lock_overlay: TextureRect = $LockOverlay
@onready var select_button: Button = $VBoxContainer/SelectButton
@onready var animation_player: AnimationPlayer = $VBoxContainer/SelectButton/AnimationPlayer

func _ready() -> void:
	# Создаем и присваиваем пустой стиль без фона
	var empty_style = StyleBoxEmpty.new()
	add_theme_stylebox_override("panel", empty_style)
	select_button.pressed.connect(_on_button_down)
	
	# Запускаем анимацию покоя при старте (если она есть)
	if animation_player.has_animation("normal"):
		animation_player.play("normal")
	
	update_ui()

func update_ui() -> void:
	# Рисуем звёздочки
	if stars_label:
		var stars_str = ""
		for i in range(3):
			if i < stars_earned:
				stars_str += "★"
			else:
				stars_str += "☆"
		stars_label.text = stars_str
		
	# Логика блокировки: если уровень закрыт, включаем замок и выключаем кнопку
	select_button.disabled = not is_unlocked
	if lock_overlay:
		lock_overlay.visible = not is_unlocked
		
func _on_button_down() -> void:
	if animation_player.has_animation("pressed"):
		animation_player.play("pressed")
	await get_tree().create_timer(0.24).timeout
	if is_unlocked:
		level_selected.emit(level_index)
