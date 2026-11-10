extends Control

# Переменная для хранения прошедшего времени в секундах
var time_elapsed: float = 0.0
var is_timer_active: bool = true

# Ссылка на Label в интерфейсе, где будет отображаться время
@onready var timer_label: Label = $Timerlabel

func _process(delta: float) -> void:
	if is_timer_active:
		# Увеличиваем время на количество секунд, прошедших с прошлого кадра
		time_elapsed += delta
		update_timer_label()

# Функция для красивого форматирования времени (например: 01:25.40)
func update_timer_label() -> void:
	var minutes: int = int(time_elapsed) / 60
	var seconds: int = int(time_elapsed) % 60
	var milliseconds: int = int((time_elapsed - int(time_elapsed)) * 100)
	
	# Форматируем строку в вид "00:00.00"
	timer_label.text = "%02d:%02d.%02d" % [minutes, seconds, milliseconds]

# Остановить таймер (например, когда мяч долетел до планеты)
# В скрипте таймера (например, TimerManager или TimerLabel)
func stop_timer() -> void:
	is_timer_active = false
	hide() # Надежно скрывает графический узел
	
	if GameManager:
		GameManager.last_level_time = time_elapsed
