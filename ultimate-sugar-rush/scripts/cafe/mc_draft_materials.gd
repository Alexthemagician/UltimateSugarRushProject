class_name MCDraftMaterials
extends RefCounted

const TEXTURE_ROOT := "res://assets/3d/characters/mc_draft_textures/"

static func apply(root: Node) -> void:
	for mesh_node: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for surface in mesh_node.mesh.get_surface_count():
			var material := mesh_node.get_surface_override_material(surface)
			if not material is BaseMaterial3D:
				continue
			match material.resource_name.to_lower():
				"base4": _bind(material, "MC.Fabric2_BaseColor.png", "MC.Fabric2_Normal.png")
				"fabric": _bind(material, "MC.Fabric_BaseColor.png", "MC.Fabric_Normal.png", "MC.low_Fabric_Roughness.png")
				"hair": _bind(material, "MC.Hair_BaseColor.png", "MC.Hair_Normal.png", "MC.Hair_Roughness.png")
				"hair2": _bind(material, "MC.Hairpin_BaseColor.png", "MC.low_Hair2_Normal.png", "MC.low_Hair2_Roughness.png")
				"metal": _bind(material, "MC.BrowsMouth_BaseColor.png", "", "MC.BrowsMouth_Roughness.png", true)
				"wood": _bind(material, "MC.Eyes_BaseColor.png", "", "MC.Eyes_Roughness.png", true)
				"base2": _bind(material, "MC.Blush_BaseColor.png", "", "", true)
				"base3": _bind(material, "MC.Fabric3_BaseColor.png", "MC.Fabric3_Normal.png")

static func _bind(material: BaseMaterial3D, albedo_file: String, normal_file := "", roughness_file := "", transparent := false) -> void:
	material.albedo_color = Color.WHITE
	material.albedo_texture = load(TEXTURE_ROOT + albedo_file) as Texture2D
	if not normal_file.is_empty():
		material.normal_enabled = true
		material.normal_texture = load(TEXTURE_ROOT + normal_file) as Texture2D
	if not roughness_file.is_empty():
		material.roughness_texture = load(TEXTURE_ROOT + roughness_file) as Texture2D
		material.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	if transparent:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
