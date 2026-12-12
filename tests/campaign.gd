extends SceneTree

var game
var ui
var path:="user://puzzle_check_%d_%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()]

func _initialize():
	call_deferred("run")

func draw_frame():
	await process_frame
	await RenderingServer.frame_post_draw

func reload_game():
	if is_instance_valid(game):
		game.queue_free()
		await draw_frame()
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	game.save_path=path
	root.add_child(game)
	ui=game.ui
	await draw_frame()
	assert(game.screen=="home")

func mouse(p:Vector2,down:bool):
	var event:=InputEventMouseButton.new()
	event.position=ui.get_global_transform()*p
	event.button_index=MOUSE_BUTTON_LEFT
	event.pressed=down
	root.push_input(event,true)

func click(p:Vector2):
	mouse(p,true)
	mouse(p,false)
	await draw_frame()

func press(id:String):
	assert(ui.buttons.has(id),"%s missing from %s"%[id,game.screen])
	await click(ui.buttons[id].get_center())

func key(code):
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
	await draw_frame()

func spin(index:int,dx:float):
	if not ui.controls_open:await press("controls")
	var p:=Vector2(96+116*index,664)
	mouse(p,true)
	var e:=InputEventMouseMotion.new()
	e.relative=Vector2(dx,0)*ui.scale
	e.position=ui.get_global_transform()*(p+Vector2(dx,0))
	root.push_input(e,true)
	mouse(p+Vector2(dx,0),false)
	await draw_frame()

func moon(fraction:float):
	await click(Vector2(496+608*fraction,810))
	for frame in 135:
		if game.target==game.phase:break
		await process_frame
	assert(game.phase==game.target)
	await draw_frame()

func reject():
	var old=game.cleared
	assert(not game.can_take)
	await press("verify")
	assert(game.screen=="play" and game.cleared==old and game.message_time>0.)

func solve(i:int):
	assert(game.screen=="play" and game.level==i)
	await reject()
	match i:
		0:
			await moon(.25)
			assert(game.phase==.25)
			await spin(0,-61)
			assert(game.bed_yaw<0 and game.study_yaw<-.37)
			await key(KEY_R)
			await spin(1,130)
			assert(game.room.star.visible)
		1:
			await spin(1,110)
			assert(game.room.reflected and not game.room.in_season)
			await reject()
			await spin(0,54)
			await moon(.75)
			assert(not game.room.reflected and game.room.in_season)
			await reject()
			await spin(0,-54)
		2:
			await moon(.25)
			assert(game.room.connected and game.room.lamp_light.visible)
			await reject()
			await moon(0.)
			assert(not game.room.connected and not game.room.retained)
			await reject()
			await moon(.25)
			await spin(1,-164)
			assert(game.room.retained and not game.room.connected)
			assert(not game.room.lamp_light.visible and game.room.wings[0].visible)
		3:
			await spin(1,-188)
			await moon(.25)
			assert(game.room.seated and not game.room.trimmed and not game.room.coupling.visible)
			await reject()
			await spin(2,98)
			assert(game.room.coupling.visible)
		4:
			assert(game.glass.visible)
			await click(game.project(game.glass))
			await moon(.75)
			assert(game.room.frozen and not game.room.flowering)
			await reject()
			await key(KEY_F)
			assert(game.room.flowering)
			await moon(.5)
			assert(not game.room.flowering and game.room.visiting)
			await reject()
			await moon(.75)
			await press("freeze_label")
			await moon(.5)
			assert(game.room.flowering and game.room.visiting)
			await reject()
			await spin(0,148)
	assert(game.can_take and game.screen=="play")
	if i==0:await click(game.focus_point())
	elif i==1:await key(KEY_ENTER)
	else:await press("verify")
	assert(game.screen=="show" and game.cleared&(1<<i) and not game.save_error)
	if i==3:
		for j in 6:await process_frame
		assert(game.room.player.playing and game.room.dancer.rotation.y!=0. and game.room.drum.rotation.x!=0.)
	if i==1:
		for j in 220:
			if game.screen=="win":break
			await process_frame
		await draw_frame()
	else:await key(KEY_SPACE)
	assert(game.screen=="win")
	print("PASS act ",i+1," | cleared ",game.cleared," collected ",game.collected)

func run():
	await reload_game()
	assert(game.cleared==0 and game.collected==0)
	await press("map")
	assert(ui.buttons.has("act0") and not ui.buttons.has("act1"))
	await click(Vector2(1315,472))
	assert(game.screen=="map")
	await press("back")
	await press("settings")
	await press("volsong-")
	await press("volfx+")
	await key(KEY_ESCAPE)
	await press("about")
	await press("back")
	await press("continue")
	assert(not ui.controls_open and not ui.feedback_open)
	await press("controls")
	assert(ui.controls_open)
	await press("controls")
	assert(not ui.controls_open)
	await press("feedback")
	assert(ui.feedback_open)
	await press("feedback")
	assert(not ui.feedback_open)
	await key(KEY_H)
	assert(game.hint==1)
	await key(KEY_ESCAPE)
	await press("album")
	await key(KEY_B)
	assert(game.screen=="pause")
	await press("resume")
	await solve(0)
	await reload_game()
	assert(game.music_level==2 and game.effects_level==4 and game.cleared==1 and game.collected==0)
	await press("map")
	assert(ui.buttons.has("act1") and not ui.buttons.has("act2"))
	await press("back")
	await press("continue")
	for i in range(1,5):
		await solve(i)
		await press("next")
	assert(game.screen=="end" and game.cleared==31 and game.collected==0)
	print("PASS ending with empty album")
	await reload_game()
	assert(game.cleared==31 and game.collected==0)
	await press("map")
	for i in [4,3,0,2,1]:
		await press("act%d"%i)
		await solve(i)
		await press("keep")
		assert(not ui.buttons.has("keep"))
		await press("map")
	await reload_game()
	assert(game.collected==31 and game.cleared==31)
	await press("album")
	await press("left")
	assert(game.reading==4)
	await press("right")
	assert(game.reading==0)
	await key(KEY_B)
	await press("continue")
	assert(game.level==0 and game.collected==31)
	await key(KEY_ESCAPE)
	await press("home")
	assert(game.screen=="home")
	game.queue_free()
	for frame in 6:await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS menu, locks, hints, retry, rejection, audio, five optional keeps, reload and replay")
	quit()
