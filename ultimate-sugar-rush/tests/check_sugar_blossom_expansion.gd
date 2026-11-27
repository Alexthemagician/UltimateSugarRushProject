extends SceneTree

var failures:=0
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok: failures+=1; push_error(message)

func fresh_board(seed_positions: Array[Vector2i]) -> MatchThreeBoard:
	var board:=MatchThreeBoard.new(); root.add_child(board); await process_frame
	board.configure_frosted_sugar(seed_positions); board.reset_board(); await process_frame
	return board

func run() -> void:
	var progress:=root.get_node("CafeProgress")
	var save:=root.get_node("SaveSystem")
	for level in range(1,12):
		save.set_value("progression","level_%d_complete" % level,true)
		save.set_value("progression","level_%d_unlocked" % (level+1),true)
	check(progress.can_enter_stage(0,10),"Sugar Blossom exposes eleven playable stages")
	for stage_index in range(8,11):
		progress.region=0; progress.stage=stage_index
		check(progress.board_scene_for_stage(stage_index,0)=="res://scenes/match3/challenge_match.tscn","New Sugar Blossom stage uses match-3")
		var game=load("res://scenes/match3/challenge_match.tscn").instantiate(); root.add_child(game); await process_frame
		check(game.piece_textures.size()==4 and game.piece_textures.all(func(texture): return texture!=null),"Board %d loads four new food pieces" % (stage_index+1))
		check(game.sugar_requirement==[24,34,44][stage_index-8],"Board %d has increasing frosted-sugar objective" % (stage_index+1))
		check(game.board.frosted_sugar_count()==[2,3,4][stage_index-8],"Board %d starts with its designed sugar seeds" % (stage_index+1))
		game.queue_free(); await process_frame
	progress.region=0
	var map=load("res://scenes/map/world_map.tscn").instantiate(); root.add_child(map); await process_frame; await process_frame
	check(map.find_child("Level9",true,false)!=null and map.find_child("Level10",true,false)!=null and map.find_child("Level11",true,false)!=null,"Scrollable Sugar Blossom map contains boards 9–11")
	var scroller:=map.find_child("SugarMapScroller",true,false) as ScrollContainer
	check(scroller!=null and scroller.get_v_scroll_bar().max_value>1080,"Sugar Blossom route has real vertical scroll range")
	map.queue_free(); await process_frame
	var board:=await fresh_board([Vector2i(0,0)])
	board._spread_frosted_sugar({Vector2i(1,0):true},{Vector2i(1,0):true})
	check(board.frosted_sugar_cells.has(Vector2i(1,0)),"A match beside sugar spreads onto the matched tile")
	var saved_sugar: Array=board.frosted_sugar_positions(); board.restore_frosted_sugar(saved_sugar)
	check(board.frosted_sugar_cells.has(Vector2i(0,0)) and board.frosted_sugar_cells.has(Vector2i(1,0)),"Frosted sugar tile positions survive save restoration")
	board.cells[4][4].special=MatchThreeBoard.Special.BOMB
	var bomb_clear: Dictionary={Vector2i(4,4):true}; board._expand_triggered_specials(bomb_clear); board._spread_frosted_sugar(bomb_clear,bomb_clear)
	var bomb_tiles:=0
	for y in range(3,6):
		for x in range(3,6):
			if board.frosted_sugar_cells.has(Vector2i(x,y)): bomb_tiles+=1
	check(bomb_tiles==9,"Bomb adds a complete 3×3 sugar grid")
	board.queue_free(); await process_frame
	board=await fresh_board([Vector2i(0,0)]); board.cells[3][2].special=MatchThreeBoard.Special.ROW
	var row_clear: Dictionary={Vector2i(2,3):true}; board._expand_triggered_specials(row_clear); board._spread_frosted_sugar(row_clear,row_clear)
	check(range(8).all(func(x): return board.frosted_sugar_cells.has(Vector2i(x,3))),"Line rocket adds sugar along its full line")
	board.queue_free(); await process_frame
	board=await fresh_board([Vector2i(0,0)]); board.cells[2][2].special=MatchThreeBoard.Special.FLYER
	var flyer_clear: Dictionary={Vector2i(2,2):true,Vector2i(5,5):true,Vector2i(6,5):true,Vector2i(5,6):true}; board._spread_frosted_sugar(flyer_clear,flyer_clear)
	check([Vector2i(5,5),Vector2i(6,5),Vector2i(5,6)].all(func(pos): return board.frosted_sugar_cells.has(pos)),"Arc rocket adds three sugar tiles at its landing area")
	board.queue_free(); await process_frame
	board=await fresh_board([Vector2i(0,0)]); board.cells[1][1].special=MatchThreeBoard.Special.TARGET
	var disco_clear: Dictionary={Vector2i(1,1):true,Vector2i(2,2):true,Vector2i(4,4):true,Vector2i(7,7):true}; board._spread_frosted_sugar(disco_clear,disco_clear)
	check(disco_clear.keys().all(func(pos): return board.frosted_sugar_cells.has(pos)),"Disco ball adds sugar everywhere it clears")
	board.queue_free()
	print("Sugar Blossom expansion: %d failures" % failures)
	quit(failures)
