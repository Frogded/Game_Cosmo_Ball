extends Node2D

@export var ring_color: Color = Color(0.3, 0.7, 1.0, 0.25) # Голубой с прозрачностью
@export var line_width: float = 2.0

var radius: float = 100.0 # Временное значение, которое перезапишется при старте

func _ready():
	# Находим родительский узел (GravityArea)
	var parent_area = get_parent()
	
	if parent_area is Area2D:
		# Ищем среди его детей узел CollisionShape2D
		for child in parent_area.get_children():
			if child is CollisionShape2D:
				# Проверяем, что форма коллайдера — это круг (CircleShape2D)
				if child.shape is CircleShape2D:
					radius = child.shape.radius
					break
	
	# Принудительно вызываем отрисовку с полученным радиусом
	queue_redraw()

func _draw():
	# Рисуем окружность по автоматически полученному радиусу
	draw_arc(Vector2.ZERO, radius, 0, TAU, 128, ring_color, line_width)
