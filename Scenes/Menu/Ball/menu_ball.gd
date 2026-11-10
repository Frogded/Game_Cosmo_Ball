extends RigidBody2D

@export var min_speed: float = 300.0
@export var max_speed: float = 500.0
@export var stop_threshold: float = 30.0 # Скорость, ниже которой считаем, что мяч остановился
@export var restart_delay: float = 0.3   # Задержка перед новым ударом, чтобы он не дергался во время отскоков

var stop_timer: float = 0.0

func _ready() -> void:
	# Ждем один кадр, чтобы физический движок полностью инициализировал тело
	await get_tree().process_frame
	apply_random_impulse()

func apply_random_impulse() -> void:
	# Генерируем случайный угол для полета (в радианах от 0 до 360 градусов)
	var random_angle = randf() * TAU
	var speed = randf_range(min_speed, max_speed)
	
	# Придаем нашему RigidBody2D мгновенный импульс (толчок) в случайном направлении
	linear_velocity = Vector2(cos(random_angle), sin(random_angle)) * speed

func _physics_process(delta: float) -> void:
	# Проверяем текущую скорость мяча
	if linear_velocity.length() < stop_threshold:
		stop_timer += delta
		# Если мяч пробыл в почти неподвижном состоянии дольше времени задержки — бьем снова
		if stop_timer >= restart_delay:
			stop_timer = 0.0
			apply_random_impulse()
	else:
		# Если мяч летит или катится, сбрасываем таймер остановки
		stop_timer = 0.0
