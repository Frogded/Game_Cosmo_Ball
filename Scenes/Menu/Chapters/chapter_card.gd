extends PanelContainer
class_name ChapterCard

signal chapter_selected(chapter_index: int)

@export var chapter_index: int = 0
@export var chapter_title: String = "Глава 1"
# НОВАЯ переменная для хранения текстуры (картинки)
@export var chapter_texture: Texture2D
@export var is_unlocked: bool = true
@export var stars_collected: int = 0
@export var max_stars: int = 15
@export var animation_player: AnimationPlayer

# Ссылка на новый узел TextureRect
@onready var chapter_image_node: TextureRect = $ChapterImage 
@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var stars_label: Label = $VBoxContainer/StarsLabel
@onready var lock_icon: Control = $LockOverlay
@onready var select_button: Button = $VBoxContainer/SelectButton

func _ready() -> void:
	update_ui()
	select_button.pressed.connect(_on_button_down)
	
	if animation_player.has_animation("normal"):
		animation_player.play("normal")

func update_ui() -> void:
	if title_label:
		title_label.text = chapter_title
	if stars_label:
		stars_label.text = "%d / %d ★" % [stars_collected, max_stars]
		
	# НОВАЯ ЛОГИКА: устанавливаем картинку, если она передана
	if chapter_image_node and chapter_texture:
		chapter_image_node.texture = chapter_texture

	select_button.disabled = not is_unlocked
	if lock_icon:
		lock_icon.visible = not is_unlocked

func _on_button_down() -> void:
	if animation_player.has_animation("pressed"):
		animation_player.play("pressed")
	await get_tree().create_timer(0.24).timeout
	
	if is_unlocked:
		chapter_selected.emit(chapter_index)
