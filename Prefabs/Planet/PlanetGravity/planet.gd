@tool
extends StaticBody2D # Или Node2D, если корневой узел у вас другой

# Экспортируемая переменная, которая будет видна в Инспекторе для каждой планеты на уровне
@export var gravity_strength: float = 1000.0:
	set(value):
		gravity_strength = value
		_update_gravity()

# Путь к вашей зоне притяжения внутри сцены планеты (замените "$GravityArea" на имя вашей ноды Area2D)
@onready var gravity_area: Area2D = $GravityArea

func _ready() -> void:
	_update_gravity()

func _update_gravity() -> void:
	if gravity_area:
		# 1. Если вы используете встроенную гравитацию Godot в Area2D:
		gravity_area.gravity = gravity_strength
		
		# 2. ИЛИ если у вашей Area2D есть свой скрипт кастомного притяжения, 
		# можно передавать силу туда (раскомментируйте строку ниже, если нужно):
		# if gravity_area.has_method("set_custom_gravity"):
		#     gravity_area.set_custom_gravity(gravity_strength)
