extends "res://experiments/borrowed_sky/sky.gd"

const Book=preload("res://campaign/chapters.gd")
const ACTS=[preload("res://experiments/borrowed_sky/stage.gd"),preload("res://campaign/flower.gd"),preload("res://campaign/circuit.gd"),preload("res://campaign/music_box.gd"),preload("res://campaign/still.gd")]
const LAST=4
const COMPLETE=(1<<(LAST+1))-1
@onready var glass:Node3D=$Hourglass
var flip:Tween
var screen:="home"
var previous:="home"
var level:=0
var cleared:=0
var collected:=0
var reading:=0
var cursor_level:=0
var save_path:="user://moon_puzzles.cfg"
var save_error:=false
var music_level:=3
var effects_level:=3
var result_time:=0.
var message:=""
var message_time:=0.
var last_status:=""
var last_hover:=""
var attempts:=0

func _ready() -> void:
	super._ready()
	var config:=ConfigFile.new()
	if config.load(save_path)==OK:
		cleared=int(config.get_value("journey","cleared",0))&COMPLETE
		collected=int(config.get_value("journey","collected",0))&cleared
		cursor_level=clampi(config.get_value("journey","current",0),0,unlocked())
		music_level=clampi(config.get_value("mix","piano",3),0,5)
		effects_level=clampi(config.get_value("mix","gears",3),0,5)
	if cleared==15 and not config.has_section_key("journey","levels"):cursor_level=4
	apply_mix()
	ui.queue_redraw()

func apply_mix() -> void:
	$Piano.volume_linear=music_level*.058
	sound.set_level(effects_level*.19)
	if room.has_method("set_volume"):room.set_volume(effects_level*.19)

func save_progress() -> void:
	var file:=ConfigFile.new()
	file.set_value("journey","cleared",cleared)
	file.set_value("journey","collected",collected)
	file.set_value("journey","current",cursor_level)
	file.set_value("journey","levels",ACTS.size())
	file.set_value("mix","piano",music_level)
	file.set_value("mix","gears",effects_level)
	save_error=file.save(save_path)!=OK
	ui.queue_redraw()

func unlocked() -> int:
	for i in LAST+1:
		if not cleared&(1<<i):return i
	return LAST

func switch_screen(value:String) -> void:
	screen=value
	glass.visible=level==4 and value!="home"
	drag=""
	pressed=0
	turning=false
	message=""
	message_time=0.
	sound.release()
	room.set_process(value in ["play","show","win","home","end"])
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	ui.buttons.clear()
	ui.queue_redraw()

func start(which:int) -> void:
	if which<0 or which>unlocked():return
	level=which
	if flip:flip.kill()
	glass.rotation.z=0.
	glass.position.y=1.19
	$Hourglass/Glow.visible=false
	if level==4:ui.controls_open=false
	cursor_level=which
	if flip:flip.kill()
	glass.rotation.z=0.
	glass.position.y=1.19
	$Hourglass/Glow.visible=false
	if level==4:ui.controls_open=false
	room.get_parent().remove_child(room)
	room.queue_free()
	room=ACTS[level].new()
	room.position.y=1.
	add_child(room)
	var pose:Vector3=Book.STARTS[level]
	bed_yaw=pose.x
	study_yaw=pose.y
	base_yaw=0.
	target=pose.z
	phase=target
	hint=0
	selected=0
	can_take=false
	attempts=0
	switch_screen("play")
	apply_mix()
	refresh()
	save_progress()

func refresh() -> void:
	message_time=0.
	room.show_at(phase,bed_yaw,study_yaw,base_yaw)
	var ready_now:bool=room.illuminated
	if level==0:ready_now=ready_now and cos(bed_yaw+room.target.rotation.y)>.23
	if ready_now and not can_take and screen=="play":sound.latch.play()
	can_take=ready_now
	instrument.dial.rotation.y=base_yaw
	wheels[0].rotation.y=bed_yaw
	wheels[1].rotation.y=study_yaw
	instrument.set_phase(phase)
	ui.queue_redraw()

func status() -> String:
	if can_take:return Book.READY[level]
	if level!=0:return room.feedback
	if not room.lit_source:return "灯离开了金色一侧。"
	if not room.lit_screen:return "把整块星盘转回蓝侧。"
	if room.illuminated:return "把床头转到面前。"
	return "灯亮着，光还没照到星盘。"

func note(s:String) -> void:
	message=s
	message_time=2.7
	ui.queue_redraw()

func focus_point() -> Vector2:
	return project(room.star)

func confirm() -> void:
	if screen!="play" or drag!="" or phase!=target:return
	if not can_take:
		attempts+=1
		note(status())
		return
	if level>0:room.activate()
	if level!=3:sound.pickup.play()
	cleared|=1<<level
	cursor_level=mini(level+1,LAST) if cleared!=COMPLETE else level
	save_progress()
	result_time=[1.1,1.6,1.35,3.9,2.85][level]
	switch_screen("show")

func panel(value:String) -> void:
	previous=screen
	if value=="album":reading=level if screen!="home" else 0
	switch_screen(value)

func back() -> void:
	match screen:
		"play":switch_screen("pause")
		"pause":switch_screen("play")
		"map","album","settings","about":switch_screen(previous)
		"show":switch_screen("win")
		"win","end":switch_screen("home")

func action(id:String) -> void:
	match id:
		"continue":start(0 if cleared==COMPLETE else cursor_level)
		"resume":switch_screen("play")
		"map","album","settings","about":panel(id)
		"home":switch_screen("home")
		"back":back()
		"retry":start(level)
		"verify":confirm()
		"freeze","freeze_label":
			if level!=4 or screen!="play" or drag!="" or target!=phase:return
			room.toggle_time()
			sound.latch.play()
			if flip:flip.kill()
			flip=create_tween().set_trans(Tween.TRANS_SINE)
			flip.tween_property(glass,"position:y",1.43,.16)
			flip.tween_property(glass,"rotation:z",PI if room.frozen else 0.,.45)
			flip.tween_property(glass,"position:y",1.19,.16)
			$Hourglass/Glow.visible=room.frozen
			refresh()
		"hint":
			hint=(hint+1)%4
			message_time=0.
		"controls":ui.controls_open=not ui.controls_open
		"feedback":ui.feedback_open=not ui.feedback_open
		"left":reading=wrapi(reading-1,0,ACTS.size())
		"right":reading=wrapi(reading+1,0,ACTS.size())
		"keep":
			if screen=="win" and cleared&(1<<level) and not collected&(1<<level):
				collected|=1<<level
				sound.pickup.play()
				save_progress()
		"next":
			if screen=="win":
				if level==LAST:switch_screen("end")
				else:start(level+1)
		"quit":get_tree().quit()
		_:
			if id.begins_with("act"):start(id.right(1).to_int())
			elif id.begins_with("vol"):
				var change:=1 if id.ends_with("+") else -1
				if "song" in id:music_level=clampi(music_level+change,0,5)
				else:effects_level=clampi(effects_level+change,0,5)
				apply_mix()
				save_progress()
				sound.latch.play()
	ui.queue_redraw()

func _process(delta:float) -> void:
	elapsed+=delta
	var mouse:Vector2=ui.get_local_mouse_position()
	var hover:String=ui.pick(mouse)
	if screen=="play" and can_take and mouse.distance_to(focus_point())<53:hover="verify"
	if hover!=last_hover:
		last_hover=hover
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hover!="" else Input.CURSOR_ARROW)
		ui.queue_redraw()
	if screen=="show":
		result_time-=delta
		if result_time<=0:switch_screen("win")
		return
	if screen!="play":return
	if message_time>0.:
		message_time-=delta
		if message_time<=0.:ui.queue_redraw()
	var step:=float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q))
	if step!=0:target=fposmod(target+step*delta*.12,1.)
	var spin:=Input.get_axis("ui_left","ui_right")
	if spin!=0 and drag=="":turn(selected,spin*delta*1.07)
	if target!=phase:
		var diff:=wrapf(target-phase,-.5,.5)
		var increment:=diff*(1.-exp(-delta*18.))
		phase=target if absf(diff)<.00015 else fposmod(phase+increment,1.)
		sound.rotate_by(increment*TAU)
		turning=true
		refresh()
	elif turning and drag.is_empty() and spin==0:finish_turn(false)
	if can_take:ui.queue_redraw()

func _input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			back()
			return
		if event.keycode==KEY_B:
			if screen=="album":back()
			elif screen in ["home","pause","play","win","end"]:panel("album")
			return
		if event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			match screen:
				"home":action("continue")
				"pause":action("resume")
				"play":confirm()
				"show":switch_screen("win")
				"win":action("next")
				"end":action("home")
			return
		if screen=="album":
			if event.keycode==KEY_LEFT:action("left")
			if event.keycode==KEY_RIGHT:action("right")
		if screen=="play":
			match event.keycode:
				KEY_R:start(level)
				KEY_F:action("freeze")
				KEY_H:action("hint")
				KEY_1,KEY_2,KEY_3:
					selected=[-1,1,0][event.keycode-KEY_1]
					ui.queue_redraw()
	if event is InputEventMouseMotion and drag!="" and screen=="play":
		var p:Vector2=ui.get_global_transform().affine_inverse()*event.position
		if not moved and down.distance_to(p)<3:return
		var dx:float=event.relative.x/ui.scale.x if moved else p.x-down.x
		moved=true
		match drag:
			"spin":turn(selected,dx*.005)
			"moon":target=fposmod(target+dx/720.,1.)
			"slider":target=ui.slider_phase(p.x)
		return
	if not event is InputEventMouseButton:return
	var p:Vector2=ui.get_global_transform().affine_inverse()*event.position
	var button:int=event.button_index
	if not event.pressed:
		if pressed==button:
			if drag=="spin":finish_turn(moved and level not in [2,4])
			if drag=="moon" and not moved and button==MOUSE_BUTTON_LEFT:target=fposmod(target+.125,1.)
			drag=""
			pressed=0
		return
	if not drag.is_empty():return
	if button==MOUSE_BUTTON_LEFT:
		var id:String=ui.pick(p)
		if id!="":
			action(id)
			return
	if screen!="play":return
	var lunar:bool=button==MOUSE_BUTTON_RIGHT or button in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN] or ui.track.has_point(p) or p.distance_to(project(instrument.crown))<57 or p.distance_to(project(instrument.hand))<24
	if button in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		target=fposmod(target+(.0125 if button==MOUSE_BUTTON_WHEEL_UP else -.0125)*event.factor,1.)
		return
	down=p
	moved=false
	pressed=button
	if button==MOUSE_BUTTON_RIGHT:drag="moon"
	if button!=MOUSE_BUTTON_LEFT:return
	if ui.track.has_point(p):
		drag="slider"
		target=ui.slider_phase(p.x)
		if absf(target-snappedf(target,.125))<.034:target=snappedf(target,.125)
	elif lunar:drag="moon"
	elif can_take and p.distance_to(focus_point())<53:confirm()
	else:
		var i:int=ui.handle_at(p)
		if event.shift_pressed:selected=0
		elif i!=2:selected=i
		elif level==4 and p.distance_to(focus_point())<98:selected=-1
		else:selected=room.side_at(camera,event.position)
		drag="spin"
		ui.queue_redraw()
