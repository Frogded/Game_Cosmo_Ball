extends Control

signal open_level_grid(chapter_index: int)

# 1. Сцена самой карточки главы (перетащи сюда свой chapter_card.tscn в Инспекторе)
@export var chapter_card_scene: PackedScene

# Данные о главах: название, статус, звёзды, путь к уровням и картинка на фон
var chapters_data = [
	{
		"title": "Земная Орбита", 
		"unlocked": true, 
		"stars": 0, 
		"max_stars": 15,
		"scene_path": "res://Scenes/Chapters/level_select.tscn", # Укажи свой путь к уровням 1 главы
		"bg_image": "res://Scenes/Menu/Chapters/BackGrounds/1.png"        # Укажи путь к картинке 1 главы
	},
	{
		"title": "Гравитационный Шторм", 
		"unlocked": false, 
		"stars": 5, 
		"max_stars": 15,
		"scene_path": "res://Scenes/Levels/Chapter2_Levels.tscn", # Укажи свой путь к уровням 2 главы
		"bg_image": "res://Scenes/Menu/Chapters/BackGrounds/2.png"         # Укажи путь к картинке 2 главы
	},
	{
		"title": "Астероидный Пояс", 
		"unlocked": false, 
		"stars": 0, 
		"max_stars": 15,
		"scene_path": "res://Scenes/Levels/Chapter3_Levels.tscn", # Укажи свой путь к уровням 3 главы
		"bg_image": "res://Art/Menu/chapter3_preview.png"         # Укажи путь к картинке 3 главы
	}
]

# Ссылка на твой вертикальный контейнер, куда будут добавляться карточки
@onready var chapter_container: VBoxContainer = $MarginContainer2/HBoxContainer/VBoxContainer

func _ready() -> void:
	setup_chapters()

func setup_chapters() -> void:
	# Очищаем контейнер перед генерацией (чтобы карточки не дублировались)
	for child in chapter_container.get_children():
		child.queue_free()
		
	# Проверка безопасности: назначена ли сцена карточки в инспекторе
	if not chapter_card_scene:
		print("Внимание: Не назначена сцена карточки главы (chapter_card_scene) в Инспекторе!")
		return

	# Создаем карточку для каждой главы из массива данных
	for i in range(chapters_data.size()):
		var data = chapters_data[i]
		
		# Создаем экземпляр карточки
		var card = chapter_card_scene.instantiate() as ChapterCard
		if card:
			# Передаем базовые данные в карточку
			card.chapter_index = i
			card.chapter_title = data["title"]
			card.is_unlocked = data["unlocked"]
			card.stars_collected = data["stars"]
			card.max_stars = data["max_stars"]
			
			var image_path = data.get("bg_image", "")
			if image_path != "":
				var texture = load(image_path)
				if texture:
					card.chapter_texture = texture
			
			# Добавляем карточку в контейнер на сцене
			chapter_container.add_child(card)
			
			# Обновляем визуальное отображение текста и картинок внутри карточки
			card.update_ui()
			
			# Подключаем сигнал нажатия на карточку
			card.chapter_selected.connect(_on_chapter_selected)

func _on_chapter_selected(chapter_index: int) -> void:
	print("Выбрана глава: ", chapter_index + 1)
	
	# Ищем родительский узел, у которого есть функция open_level_grid
	var current_parent = get_parent()
	while current_parent:
		if current_parent.has_method("open_level_grid"):
			GameManager.current_chapter_index = chapter_index
			current_parent.open_level_grid(chapter_index)
			return
		current_parent = current_parent.get_parent()
	
	print("Ошибка: Не удалось найти родительский узел с методом open_level_grid!")
