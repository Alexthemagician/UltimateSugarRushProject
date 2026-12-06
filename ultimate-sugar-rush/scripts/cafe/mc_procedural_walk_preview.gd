extends Node3D

@export var character_scene: PackedScene

func _ready() -> void:
	if character_scene == null:
		return
	var character := character_scene.instantiate() as Node3D
	character.rotation_degrees.y = 28.0
	add_child(character)
	ImportedCharacterStyle.apply(character, 0.82, false)
	character.add_child(ProceduralWalkAnimator.new())
