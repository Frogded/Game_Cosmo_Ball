extends Node

var main_menu_node: Node = null
var active_level_node: Node = null
var current_chapter_index: int = -1
var current_level_index: int = -1

var last_level_strokes: int = 0
var last_level_time: float = 0.0

# База данных всех уровней: Глава -> Массив путей к сценам уровней
# Замени пути на те, которые реально используются в твоем проекте!
var levels_database = {
	0: [
		"res://Scenes/Test/node_2d.tscn",
	],
	1: [

	]
}

var level_progress = {
	0: {
		0: {"unlocked": true, "stars": 0},
		1: {"unlocked": false, "stars": 0}
	},
	1: {
		0: {"unlocked": true, "stars": 0}
	}
}

# Функция для получения пути к следующему уровню
func get_next_level_path() -> String:
	var next_level_index = current_level_index + 1
	if levels_database.has(current_chapter_index):
		var chapter_levels = levels_database[current_chapter_index]
		if next_level_index < chapter_levels.size():
			return chapter_levels[next_level_index]
	
	# Если уровни в этой главе закончились
	return ""

func complete_level(chapter_index: int, level_index: int, earned_stars: int) -> void:
	if not level_progress.has(chapter_index):
		level_progress[chapter_index] = {}
		
	if not level_progress[chapter_index].has(level_index):
		level_progress[chapter_index][level_index] = {"unlocked": true, "stars": earned_stars}
	else:
		var old_stars = level_progress[chapter_index][level_index].get("stars", 0)
		if earned_stars > old_stars:
			level_progress[chapter_index][level_index]["stars"] = earned_stars
			
	var next_level_index = level_index + 1
	if not level_progress[chapter_index].has(next_level_index):
		level_progress[chapter_index][next_level_index] = {"unlocked": true, "stars": 0}
	else:
		level_progress[chapter_index][next_level_index]["unlocked"] = true
		
	print("Прогресс сохранен! Глава: ", chapter_index, " Уровень: ", level_index, " Звёзд: ", earned_stars)

func get_level_data(chapter_index: int, level_index: int) -> Dictionary:
	if level_progress.has(chapter_index) and level_progress[chapter_index].has(level_index):
		return level_progress[chapter_index][level_index]
	
	if chapter_index == 0 and level_index == 0:
		return {"unlocked": true, "stars": 0}
		
	return {"unlocked": false, "stars": 0}
