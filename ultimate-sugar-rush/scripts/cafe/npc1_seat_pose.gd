extends RefCounted

var _character: Node3D
var _skeleton: Skeleton3D
var _rest: Array[Transform3D] = []
var _rotations: Array[Quaternion] = []
var _legs: Array[Vector3i] = []
var _arms: Array[Vector3i] = []
var _spine: int
var _right_hand: int

func setup(character: Node3D) -> void:
	_character = character
	_skeleton = _character.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for index in _skeleton.get_bone_count():
		_rest.append(_skeleton.get_bone_global_pose(index))
		_rotations.append(_skeleton.get_bone_pose_rotation(index))
	_spine = _skeleton.find_bone("DEF-spine")
	_right_hand = _skeleton.find_bone("DEF-hand.R")
	for side in [".L", ".R"]:
		_legs.append(_chain("thigh", "shin", "foot", side))
		_arms.append(_chain("upper_arm", "forearm", "hand", side))

func apply_pose(seated: float, body_offset: Vector3, foot_offset := Vector3.ZERO) -> void:
	_character.position = body_offset * seated
	var skeleton_from_parent := _skeleton.global_basis.inverse() * _character.get_parent_node_3d().global_basis
	var skeleton_offset := skeleton_from_parent * (_character.position - foot_offset * seated)
	for chain in _legs:
		_skeleton.set_bone_pose_rotation(chain.x, _rotations[chain.x])
		_skeleton.set_bone_pose_rotation(chain.y, _rotations[chain.y])
		_skeleton.set_bone_pose_rotation(chain.z, _rotations[chain.z])
		_plant_leg(chain, _rest[chain.z].origin - skeleton_offset)

	# The torso leans furthest halfway through each transition, then straightens.
	var transition := sin(seated * PI)
	var lean := deg_to_rad(18.0 * transition + 4.0 * seated)
	_set_global_rotation(_spine, Quaternion(Vector3.RIGHT, lean) * _rest[_spine].basis.get_rotation_quaternion())
	for chain in _arms:
		_skeleton.set_bone_pose_rotation(chain.x, _rotations[chain.x])
		_skeleton.set_bone_pose_rotation(chain.y, _rotations[chain.y])
		var shoulder := _position(chain.x)
		var elbow := _position(chain.y)
		var side := 1.0 if shoulder.x > 0.0 else -1.0
		# Leave room for the jacket under the raised arms.
		var elbow_spacing := 0.33 + 0.10 * transition + 0.06 * seated
		var reach := Vector3(side * elbow_spacing, -0.9, 0.22 * seated)
		_aim(chain.x, elbow - shoulder, reach)
		var forearm := _position(chain.z) - _position(chain.y)
		var hand_direction := Vector3(side * 0.1 * seated, -1, seated * 1.85 + 0.7 * transition)
		_aim(chain.y, forearm, hand_direction)

func _plant_leg(chain: Vector3i, ankle: Vector3) -> void:
	# Solve the knee from the two segment lengths and the fixed ankle point.
	var hip := _position(chain.x)
	var upper := _rest[chain.x].origin.distance_to(_rest[chain.y].origin)
	var lower := _rest[chain.y].origin.distance_to(_rest[chain.z].origin)
	var axis := (ankle - hip).normalized()
	var distance := clampf(hip.distance_to(ankle), absf(upper - lower) + 0.0001, upper + lower - 0.0001)
	var along := (upper * upper - lower * lower + distance * distance) / (2.0 * distance)
	var knee_forward := Vector3.BACK.slide(axis).normalized()
	var knee := hip + axis * along + knee_forward * sqrt(maxf(upper * upper - along * along, 0.0))
	_aim(chain.x, _position(chain.y) - hip, knee - hip)
	_aim(chain.y, _position(chain.z) - _position(chain.y), ankle - _position(chain.y))
	_set_global_rotation(chain.z, _rest[chain.z].basis.get_rotation_quaternion())

func hand_world_position() -> Vector3:
	return _skeleton.to_global(_position(_right_hand))

func _chain(first: String, middle: String, last: String, side: String) -> Vector3i:
	return Vector3i(
		_skeleton.find_bone("DEF-" + first + side),
		_skeleton.find_bone("DEF-" + middle + side),
		_skeleton.find_bone("DEF-" + last + side)
	)

func _position(bone: int) -> Vector3:
	return _skeleton.get_bone_global_pose(bone).origin

func _aim(bone: int, current_direction: Vector3, target_direction: Vector3) -> void:
	var current := _skeleton.get_bone_global_pose(bone).basis.orthonormalized().get_rotation_quaternion()
	var delta := Quaternion(current_direction.normalized(), target_direction.normalized())
	_set_global_rotation(bone, delta * current)

func _set_global_rotation(bone: int, orientation: Quaternion) -> void:
	var parent := _skeleton.get_bone_parent(bone)
	var parent_rotation := Quaternion.IDENTITY
	if parent >= 0:
		parent_rotation = _skeleton.get_bone_global_pose(parent).basis.orthonormalized().get_rotation_quaternion()
	_skeleton.set_bone_pose_rotation(bone, (parent_rotation.inverse() * orientation).normalized())
