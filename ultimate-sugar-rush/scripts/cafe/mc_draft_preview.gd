extends Node3D

func _ready() -> void:
	ImportedCharacterStyle.apply($MCDraft)
	MCDraftMaterials.apply($MCDraft)
