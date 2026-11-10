extends Control

@onready var chapter_select_menu = $MainMenu
@onready var level_select_menu = $level_select_1

func _ready() -> void:
	GameManager.main_menu_node = self
	chapter_select_menu.visible = true
	level_select_menu.visible = false

	# Никаких connect больше не нужно! Всё работает через прямые вызовы функций.
	level_select_menu.connect("back_to_chapters_requested", _on_back_to_chapters)

# Эту функцию теперь напрямую вызывает меню глав
func open_level_grid(chapter_index: int) -> void:
	print("Переключаемся на уровни главы: ", chapter_index + 1)
	chapter_select_menu.visible = false
	level_select_menu.visible = true
	
	if level_select_menu.has_method("setup_levels_for_chapter"):
		level_select_menu.setup_levels_for_chapter(chapter_index)

func _on_back_to_chapters() -> void:
	print("Возвращаемся к выбору глав")
	level_select_menu.visible = false
	chapter_select_menu.visible = true


func load_level(level_path: String) -> void:
	var level_scene = load(level_path).instantiate()
	
	# Добавляем уровень в корень
	get_tree().root.add_child(level_scene)
	
	# ВАЖНО: говорим движку, что теперь это главная активная сцена
	get_tree().current_scene = level_scene
	
	GameManager.active_level_node = level_scene
	self.visible = false
