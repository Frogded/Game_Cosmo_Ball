extends AnimatedSprite2D

func _ready() -> void:
	# Подключаем сигнал окончания анимации, чтобы поймать момент, когда она завершится
	if not animation_finished.is_connected(_on_animation_finished):
		animation_finished.connect(_on_animation_finished)
		
	# Запускаем анимацию (замени "fade" на название твоей анимации в SpriteFrames)
	play("fade")

func _on_animation_finished() -> void:
	# Как только анимация закончилась (звезда появилась и исчезла), 
	# удаляем её из памяти, чтобы не нагружать игру
	queue_free()
