extends Node2D

# Теперь здесь список (массив) сцен звёзд. Можно добавить сколько угодно!
@export var star_scenes: Array[PackedScene] = []

# Настройка зоны спавна и частоты появления
@export var spawn_area: Rect2
@export var spawn_interval: float = 0.015  # Как часто появляются новые звезды (в секундах)

var spawn_timer: float = 0.0

func _ready() -> void:
	# Если зона спавна не задана, берем размер всего экрана
	if spawn_area == Rect2():
		spawn_area = get_viewport_rect()

func _process(delta: float) -> void:
	spawn_timer += delta
	if spawn_timer >= spawn_interval:
		spawn_timer = 0.0
		spawn_star()

func spawn_star() -> void:
	# Если список пуст, ничего не делаем
	if star_scenes.is_empty():
		return
		
	# 1. Случайным образом выбираем одну из добавленных звезд
	var random_star_scene = star_scenes.pick_random()
	var new_star = random_star_scene.instantiate()
	
	# 2. Выбираем случайную позицию внутри зоны
	var random_x = randf_range(spawn_area.position.x, spawn_area.end.x)
	var random_y = randf_range(spawn_area.position.y, spawn_area.end.y)
	new_star.position = Vector2(random_x, random_y)
	
	# 3. Случайный размер для разнообразия
	var random_scale = randf_range(1.0, 1.5)
	new_star.scale = Vector2(random_scale, random_scale)
	
	# 4. Добавляем на сцену
	add_child(new_star)
