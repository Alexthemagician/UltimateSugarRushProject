class_name ProceduralWalkAnimator
extends Node

@export var walk_enabled := true
@export_range(0.2, 4.0, 0.05) var cycles_per_second := 1.45
@export_range(0.0, 35.0, 0.5) var leg_swing_degrees := 16.0
@export_range(0.0, 35.0, 0.5) var knee_bend_degrees := 24.0
@export_range(0.0, 30.0, 0.5) var arm_swing_degrees := 14.0
@export_range(0.0, 0.04, 0.001) var hip_bob := 0.012

var _skeleton: Skeleton3D
var carrying := false
var _elapsed := 0.0
var _bones: Dictionary = {}
var _base_rotations: Dictionary = {}
var _base_positions: Dictionary = {}
var _forward_axes: Dictionary = {}

const WALK_BONES := [
	"DEF-spine",
	"DEF-thigh.L", "DEF-thigh.R",
	"DEF-shin.L", "DEF-shin.R",
	"DEF-foot.L", "DEF-foot.R",
	"DEF-upper_arm.L", "DEF-upper_arm.R",
	"DEF-forearm.L", "DEF-forearm.R",
]

func _ready() -> void:
	if _skeleton == null:
		_skeleton = _find_skeleton(get_parent())
	_cache_bones()

func _process(delta: float) -> void:
	if not walk_enabled or _skeleton == null:
		return
	_elapsed = fmod(_elapsed + delta * cycles_per_second, 1.0)
	apply_normalized_phase(_elapsed)

func setup(target: Skeleton3D) -> void:
	_skeleton = target
	_cache_bones()

func set_walking(value: bool) -> void:
	walk_enabled = value
	if not walk_enabled:
		_elapsed = 0.0
		reset_pose()

func apply_normalized_phase(normalized_phase: float) -> void:
	if _skeleton == null:
		return
	var phase := fposmod(normalized_phase, 1.0) * TAU
	var stride := sin(phase)
	var passing := cos(phase)
	var left_knee := maxf(0.0, -passing)
	var right_knee := maxf(0.0, passing)

	_set_forward_rotation("DEF-thigh.L", deg_to_rad(leg_swing_degrees) * stride)
	_set_forward_rotation("DEF-thigh.R", -deg_to_rad(leg_swing_degrees) * stride)
	_set_forward_rotation("DEF-shin.L", deg_to_rad(knee_bend_degrees) * left_knee)
	_set_forward_rotation("DEF-shin.R", deg_to_rad(knee_bend_degrees) * right_knee)

	_set_forward_rotation("DEF-upper_arm.L", -deg_to_rad(arm_swing_degrees) * stride)
	_set_forward_rotation("DEF-upper_arm.R", deg_to_rad(arm_swing_degrees) * stride)
	_set_forward_rotation("DEF-forearm.L", deg_to_rad(4.0) * left_knee)
	_set_forward_rotation("DEF-forearm.R", deg_to_rad(4.0) * right_knee)
	_apply_carry_pose()

	var hips := _bone_index("DEF-spine")
	if hips >= 0:
		var base_position: Vector3 = _base_positions[hips]
		var double_step := absf(sin(phase * 2.0))
		_skeleton.set_bone_pose_position(hips, base_position + Vector3.UP * hip_bob * double_step)

func reset_pose() -> void:
	if _skeleton == null:
		return
	for bone_index: int in _base_rotations:
		_skeleton.set_bone_pose_rotation(bone_index, _base_rotations[bone_index])
		_skeleton.set_bone_pose_position(bone_index, _base_positions[bone_index])
	_apply_carry_pose()

func _apply_carry_pose() -> void:
	if carrying:
		_set_forward_rotation("DEF-upper_arm.R", deg_to_rad(-30.0))
		_set_forward_rotation("DEF-forearm.R", deg_to_rad(-38.0))

func _cache_bones() -> void:
	_bones.clear()
	_base_rotations.clear()
	_base_positions.clear()
	_forward_axes.clear()
	if _skeleton == null:
		return
	for bone_name: String in WALK_BONES:
		var bone_index := _skeleton.find_bone(bone_name)
		if bone_index < 0:
			continue
		_bones[bone_name] = bone_index
		_base_rotations[bone_index] = _skeleton.get_bone_pose_rotation(bone_index)
		_base_positions[bone_index] = _skeleton.get_bone_pose_position(bone_index)
		var global_rest := _skeleton.get_bone_global_rest(bone_index)
		_forward_axes[bone_index] = (global_rest.basis.inverse() * Vector3.RIGHT).normalized()

func _set_forward_rotation(bone_name: String, angle: float) -> void:
	var bone_index := _bone_index(bone_name)
	if bone_index < 0:
		return
	var base_rotation: Quaternion = _base_rotations[bone_index]
	var axis: Vector3 = _forward_axes[bone_index]
	_skeleton.set_bone_pose_rotation(bone_index, base_rotation * Quaternion(axis, angle))

func _bone_index(bone_name: String) -> int:
	return int(_bones.get(bone_name, -1))

func _find_skeleton(root_node: Node) -> Skeleton3D:
	if root_node is Skeleton3D:
		return root_node
	var found := root_node.find_children("*", "Skeleton3D", true, false)
	return found[0] as Skeleton3D if not found.is_empty() else null
