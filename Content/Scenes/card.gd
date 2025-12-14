#@tool
extends Node2D
## This class is the base class Kyle created to test Cards in Godot
class_name Card


## This signal is used when the mouse enters the area of a card and emits to the card_manager class with a reference to this card as a static CARD typed variable.
signal hovered(card: Card)
## Same but when the mouse leaves
signal hovered_off(card: Card)

## The Default texture used for a card if none is selected when a Card is instantiated
const DEFAULT_TEXTURE := preload("res://Content/Textures/T_Card_Frame_Art.png")

@export var card_name := "Some Name"

@export var card_texture: Texture2D:
	set(value):
		card_texture = value
		_apply_texture()

@onready var sprite: Sprite2D = $Sprite2D

func _ready():
	_apply_texture()
	var parent = get_parent()
	if not parent:
		return
	parent.connect_card_signals(self)

func _apply_texture():
	if not sprite:
		return

	if card_texture:
		sprite.texture = card_texture
	else:
		sprite.texture = DEFAULT_TEXTURE


func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)


func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)
