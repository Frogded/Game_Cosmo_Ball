extends Control

# 1. Список сцен для кнопок, который ты настраиваешь через Инспектор!
# Сюда можно перетащить разные сцены (напр. Обычная кнопка, Кнопка-Босс, Кнопка-Бонус)

signal back_to_chapters_requested
@export var animation_player: AnimationPlayer

@export var available_button_scenes: Array[PackedScene] = []
@onready var main: Control = $".."
# Путь к сцене главного меню глав (для кнопки "Назад")
@export_file("*.tscn") var chapter_select_scene_path: String = "res://Scenes/Menu/chapter_select.tscn"

# Массив данных уровней:
# "button_type_index" указывает, какую сцену из списка available_button_scenes использовать (0, 1, 2...)
var levels_data = [
	{
		"unlocked": true, 
		"stars": 0, 
		"button_type_index": 0, # Использует 1-ю сцену из Инспектора
	},
	{
		"unlocked": true, 
		"stars": 0, 
		"button_type_index": 1, # Использует 1-ю сцену из Инспектора
	},
	{
		"unlocked": true, 
		"stars": 0, 
		"button_type_index": 2, # Использует 1-ю сцену из Инспектора
	},
	{
		"unlocked": true, 
		"stars": 0, 
		"button_type_index": 3, # Использует 1-ю сцену из Инспектора
	},
	{
		"unlocked": true, 
		"stars": 0, 
		"button_type_index": 4, # Использует 1-ю сцену из Инспектора
	}
]

@onready var grid_container: GridContainer = $MarginContainer/VBoxContainer/GridContainer
@onready var back_button: Button = $MarginContainer/VBoxContainer/HBoxContainer/Button

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	setup_levels()
	if animation_player.has_animation("normal"):
		animation_player.play("normal")

func setup_levels() -> void:
	# Очищаем контейнер перед генерацией
	for child in grid_container.get_children():
		child.queue_free()

	if available_button_scenes.is_empty():
		print("Внимание: Массив Available Button Scenes в Инспекторе пуст!")
		return

	# Создаем кнопку для каждого уровня из массива данных
	for i in range(levels_data.size()):
		var data = levels_data[i]
		var type_index = data.get("button_type_index", 0)
		
		# Проверяем, существует ли указанный индекс в массиве кнопок из Инспектора
		if type_index < 0 or type_index >= available_button_scenes.size():
			print("Ошибка: Неверный button_type_index (", type_index, ") для уровня ", i + 1)
			continue
			
		var selected_scene = available_button_scenes[type_index]
		if not selected_scene:
			continue
			
		# Создаем экземпляр выбранной сцены кнопки
		var btn = selected_scene.instantiate() as LevelButton
		if btn:
			btn.level_index = i + 1
			btn.is_unlocked = data["unlocked"]
			btn.stars_earned = data["stars"]
			
			grid_container.add_child(btn)
			btn.update_ui()
			
			# Подключаем сигнал нажатия на уровень
			btn.level_selected.connect(_on_level_selected)

func _on_level_selected(level_index: int) -> void:
	print("Выбран уровень: ", level_index)
	
	level_index = level_index - 1
	GameManager.current_level_index = level_index
	var chapter_levels = GameManager.levels_database[GameManager.current_chapter_index]
	if level_index < chapter_levels.size():
		var scene_path = chapter_levels[level_index]
		main.load_level(scene_path)


func _on_back_pressed() -> void:
	if animation_player.has_animation("pressed"):
		animation_player.play("pressed")
	await get_tree().create_timer(0.24).timeout
	#if first_level_scene:
		#get_tree().change_scene_to_file(first_level_scene)
	back_to_chapters_requested.emit()
