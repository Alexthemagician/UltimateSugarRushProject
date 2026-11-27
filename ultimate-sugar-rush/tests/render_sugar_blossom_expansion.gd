extends SceneTree
func _initialize() -> void: call_deferred("run")
func capture(name: String) -> void:
	await create_timer(0.25).timeout; await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://../tmp/%s.png" % name)
func run() -> void:
	var progress:=root.get_node("CafeProgress"); var save:=root.get_node("SaveSystem")
	for level in range(1,12): save.set_value("progression","level_%d_complete" % level,true); save.set_value("progression","level_%d_unlocked" % (level+1),true)
	progress.region=0
	var map=load("res://scenes/map/world_map.tscn").instantiate(); root.add_child(map); await process_frame; await process_frame
	var scroller:=map.find_child("SugarMapScroller",true,false) as ScrollContainer
	scroller.scroll_vertical=int(scroller.get_v_scroll_bar().max_value); await capture("sugar_map_lower")
	scroller.scroll_vertical=0; await capture("sugar_map_upper")
	map.queue_free(); await process_frame
	for stage_index in range(8,11):
		progress.stage=stage_index
		var game=load("res://scenes/match3/challenge_match.tscn").instantiate(); root.add_child(game); await process_frame
		await capture("sugar_board_%d" % (stage_index+1)); game.queue_free(); await process_frame
	quit()
