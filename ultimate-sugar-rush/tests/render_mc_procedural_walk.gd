extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var stage := Node3D.new()
	root.add_child(stage)

	var packed := load("res://assets/3d/characters/mc_game.glb") as PackedScene
	if packed == null:
		push_error("MC_game did not import as a PackedScene")
		quit(1)
		return
	var model := packed.instantiate()
	model.name = "MCGameProceduralWalk"
	model.rotation_degrees.y = 28.0
	stage.add_child(model)
	ImportedCharacterStyle.apply(model, 0.82, false)

	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		push_error("MC_game has no Skeleton3D")
		quit(1)
		return
	var animator := ProceduralWalkAnimator.new()
	animator.walk_enabled = false
	model.add_child(animator)
	animator.setup(skeletons[0] as Skeleton3D)

	_add_stage(stage)
	await create_timer(0.35).timeout

	var phases := [0.0, 0.25, 0.5, 0.75]
	for index in phases.size():
		animator.apply_normalized_phase(phases[index])
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../tmp/mc_walk_%02d.png" % index)
	quit(0)

func _add_stage(stage: Node3D) -> void:
	var ground := MeshInstance3D.new()
	var ground_mesh := CylinderMesh.new()
	ground_mesh.top_radius = 1.05
	ground_mesh.bottom_radius = 1.05
	ground_mesh.height = 0.08
	ground.mesh = ground_mesh
	ground.position.y = -0.04
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color("f6d8df")
	ground_material.roughness = 0.62
	ground.material_override = ground_material
	stage.add_child(ground)

	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("f7e8df")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("ffe9dc")
	environment.ambient_light_energy = 0.28
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.72
	world.environment = environment
	stage.add_child(world)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-45, -28, 0)
	key.light_color = Color("fff0d8")
	key.light_energy = 0.72
	key.shadow_enabled = true
	stage.add_child(key)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, 145, 0)
	fill.light_color = Color("dfd7ff")
	fill.light_energy = 0.18
	stage.add_child(fill)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 0.85, 4.25)
	camera.look_at_from_position(camera.position, Vector3(0, 0.82, 0))
	camera.fov = 27
	camera.current = true
	stage.add_child(camera)
