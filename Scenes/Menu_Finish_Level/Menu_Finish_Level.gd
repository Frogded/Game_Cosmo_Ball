extends Control

@export_category("Условия получения звезд")
@export var max_strokes_for_two_stars: int = 3   
@export var max_time_for_three_stars: float = 15.0 

@onready var next_button: Button = $VBoxContainer/HBoxContainer/Button3
@onready var retry_button: Button = $VBoxContainer/HBoxContainer/Button2
@onready var menu_button: Button = $VBoxContainer/HBoxContainer/Button
@onready var stars_label: Label = $VBoxContainer/Label

func _ready() -> void:
	next_button.pressed.connect(_on_next_pressed)
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	
	# Проверяем, есть ли следующий уровень в базе данных, чтобы изменить текст кнопки, если это финал
	if GameManager:
		var next_path = GameManager.get_next_level_path()
		if next_path == "":
			next_button.text = ""
	
	process_level_completion()

func process_level_completion() -> void:
	var player_strokes = 1
	var player_time = 0.0
	
	if GameManager:
		player_strokes = GameManager.last_level_strokes
		player_time = GameManager.last_level_time
	
	var earned_stars = 1 
	
	if player_strokes <= max_strokes_for_two_stars:
		earned_stars += 1
		
	if player_time <= max_time_for_three_stars:
		earned_stars += 1
		
	print("Уровень пройден! Удары: %d, Время: %.2fс. Звёзд: %d" % [player_strokes, player_time, earned_stars])
	
	if GameManager:
		var chapter = GameManager.current_chapter_index
		var level = GameManager.current_level_index
		if chapter != -1 and level != -1:
			GameManager.complete_level(chapter, level, earned_stars)
	
	var stars_str = ""
	for i in range(3):
		if i < earned_stars:
			stars_str += "★ "
		else:
			stars_str += "☆ "
	stars_label.text = stars_str

func _on_next_pressed() -> void:
	print("Загрузка следующего уровня...")
	queue_free()
	
	if GameManager:
		var next_path = GameManager.get_next_level_path()
		if next_path != "":
			# Увеличиваем индекс текущего уровня для GameManager
			GameManager.current_level_index += 1
			get_tree().change_scene_to_file(next_path)
		else:
			if GameManager and GameManager.main_menu_node:
				GameManager.main_menu_node.visible = true # Снова показываем меню
				get_tree().current_scene.queue_free()
	else:
		get_tree().change_scene_to_file("res://Scenes/Menu/main_menu.tscn")

func _on_retry_pressed() -> void:
	print("Перезапуск уровня...")
	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	print("Возврат к выбору уровней...")
	if GameManager:
		# 1. Снова делаем главное меню видимым
		if GameManager.main_menu_node:
			GameManager.main_menu_node.visible = true
			
		# 2. Удаляем сцену самого уровня из памяти
		if GameManager.active_level_node:
			GameManager.active_level_node.queue_free()
			GameManager.active_level_node = null
