extends Node3D

const CHARACTER := preload("res://assets/3d/characters/npc1_chest_refined.glb")
const SEATED_OFFSET := Vector3(0, -0.24, -0.21)
const SEAT_TOP := 0.22
const SIT_DURATION := 0.95
const RISE_DURATION := 0.85

var _seating := preload("res://scripts/cafe/npc1_seat_pose.gd").new()
var _time := 0.0

func _ready() -> void:
	var character := CHARACTER.instantiate() as Node3D
	add_child(character)
	ImportedCharacterStyle.apply(character, 0.82, false)
	_seating.setup(character)
	_build_chair()

func _process(delta: float) -> void:
	_time = fposmod(_time + delta, 4.8)
	var lowering := smoothstep(0.45, 0.45 + SIT_DURATION, _time)
	var rising := smoothstep(2.95, 2.95 + RISE_DURATION, _time)
	_seating.apply_pose(lowering - rising, SEATED_OFFSET)

func _build_chair() -> void:
	var cushion := StandardMaterial3D.new()
	cushion.albedo_color = Color("86c2b1")
	cushion.roughness = 0.72
	var frame := StandardMaterial3D.new()
	frame.albedo_color = Color("bc8560")
	var center_z := -0.31
	_chair_piece(Vector3(0, SEAT_TOP - 0.024, center_z), Vector3(0.39, 0.048, 0.34), cushion)
	for x in [-0.16, 0.16]:
		_chair_piece(Vector3(x, 0.10, -0.18), Vector3(0.035, 0.20, 0.035), frame)
		_chair_piece(Vector3(x, 0.24, -0.45), Vector3(0.035, 0.48, 0.035), frame)
	_chair_piece(Vector3(0, 0.43, -0.45), Vector3(0.36, 0.11, 0.045), cushion)

func _chair_piece(center: Vector3, dimensions: Vector3, material: StandardMaterial3D) -> void:
	var box := BoxMesh.new()
	box.size = dimensions
	box.material = material
	var piece := MeshInstance3D.new()
	piece.mesh = box
	piece.position = center
	add_child(piece)
