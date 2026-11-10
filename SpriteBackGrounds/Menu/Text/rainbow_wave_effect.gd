@tool
extends RichTextEffect
class_name RichTextRainbowWave

# Название нашего BBCode тега: [rainbow_wave]текст[/rainbow_wave]
var bbcode = "rainbow_wave"

func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	var frequency = char_fx.env.get("freq", 6.0)     # Скорость волны
	var height = char_fx.env.get("height", 6.0)       # Высота прыжка (в пикселях)
	var speed = char_fx.env.get("speed", 2.0)         # Скорость смены цветов

	var time = char_fx.elapsed_time

	# 1. Основной цвет — белый, а на волне бегут фиолетовый и жёлтый акценты
	var t = fposmod(time * speed + char_fx.relative_index * 0.08, 1.0)
	
	var white = Color(1.0, 1.0, 1.0)     # Чистый белый (базовый)
	var purple = Color(0.55, 0.15, 0.85) # Фиолетовый оттенок на волне
	var yellow = Color(1.0, 0.85, 0.1)   # Жёлтый акцент
	
	var final_color: Color
	if t < 0.5:
		# Большая часть текста остается белой
		final_color = white
	elif t < 0.75:
		# Плавный переход из белого в фиолетовый
		var sub_t = (t - 0.5) / 0.25
		final_color = white.lerp(purple, sub_t)
	elif t < 0.9:
		# Переход из фиолетового в яркий жёлтый
		var sub_t = (t - 0.75) / 0.15
		final_color = purple.lerp(yellow, sub_t)
	else:
		# Быстрый возврат из жёлтого обратно в белый
		var sub_t = (t - 0.9) / 0.1
		final_color = yellow.lerp(white, sub_t)
		
	char_fx.color = Color(final_color.r, final_color.g, final_color.b, char_fx.color.a)

	# 2. Скачущие буквы волной
	var wave = sin(time * frequency + char_fx.relative_index * 0.4) * height
	char_fx.transform.origin.y += wave

	return true
