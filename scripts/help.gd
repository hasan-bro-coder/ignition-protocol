extends Node3D

# --- Editable in inspector ---
@export var sections_text: Array[String] = [
	"You are a soldier. Your mission is to ignite an alien facility on fire.",
	"After a horrible accident, 
	aliens took over the facility and it was abandoned.
	 The facility is full of hostile creatures and hazards.",
	"Place C4 bombs around the facility, light them, 
	and escape before time runs out."
]

# Optional: assign 3 textures in the inspector (one per section)
@export var section_images: Array[TextureRect] = [
	$Control/TextureRect,
]

# Scene to switch to when Start is pressed (assign your main gameplay scene)
@export var game_scene: PackedScene = preload("uid://djftlwq6w442j")

# UI node paths (adjust if your tree differs)

# --- internal ---
var _index: int = 0
@onready var _image: TextureRect = $Control/TextureRect
@onready var _text: Label = $Control/Label
@onready var _back_btn: Button = $Control/Button2
@onready var _action_btn: Button = $Control/Button

func _ready() -> void:
	# sanity checksddddddd
	if sections_text.is_empty():
		push_warning("HelpController: sections_text is empty.")
	if _text == null:
		push_warning("HelpController: Text node not found.")
	if _image == null:
		push_warning("HelpController: Image node not found.")
	if _action_btn == null or _back_btn == null:
		push_warning("HelpController: Buttons not found - check node paths.")
	# hook up signals
	if _action_btn:
		_action_btn.pressed.connect(_on_action_pressed)
	if _back_btn:
		_back_btn.pressed.connect(_on_back_pressed)
	# initial display
	_index = 0
	_update_ui()

func _update_ui() -> void:
	# clamp index
	_index = clamp(_index, 0, sections_text.size() - 1)
	# update text
	if _text:
		_text.text = sections_text[_index]
	# update image if provided
	match _index:
		0:
			$Control/TextureRect.show()
		1:
			$Control/TextureRect.hide()
			$Control/TextureRect2.show()
		2:
			$Control/TextureRect2.hide()
			$Control/TextureRect3.show()
			$Control/TextureRect4.show()
		#if _index < section_images.size() and section_images[_index] != null:
			#_image.texture = section_images[_index]
			#_image.visible = true
		#else:
			#_image.texture = null
			#_image.visible = false
	# update buttons
	if _back_btn:
		_back_btn.disabled = _index == 0
	if _action_btn:
		_action_btn.text = ("Start" if _index == sections_text.size() - 1 else "Next")

func _on_action_pressed() -> void:
	if _index >= sections_text.size() - 1:
		_start_game()
	else:
		_index += 1
		_update_ui()

func _on_back_pressed() -> void:
	if _index > 0:
		_index -= 1
		_update_ui()

func _start_game() -> void:
	# optional: play a little sound or fade out here
	if game_scene:
		get_tree().change_scene_to_file("res://main.tscn")
