extends Node3D

enum Page { SEARCH, CARRY, COMPLETE }
@onready var room := $Stage
@onready var instrument := $Orrery
@onready var ui := $Canvas/Journal
@onready var camera: Camera3D = $Camera
@onready var sound := $Mechanism
var page := Page.SEARCH
var open := false
var hint := 0
var phase := .25
var target := .25
var bed_yaw := .27
var study_yaw := -.38
var base_yaw := 0.
var drag := ""
var down := Vector2.ZERO
var pressed := 0
var selected := 0
var can_take := false
var elapsed := 0.
var taken_at := -10.
var flight_start := Vector2.ZERO
var wheels: Array[Node3D]=[]
var turning := false
var moved := false

func _ready() -> void:
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	get_viewport().msaa_3d=Viewport.MSAA_2X
	sound.set_level(.57)
	$Piano.finished.connect($Piano.play)
	for i in 2:
		var wheel := Node3D.new()
		instrument.add_child(wheel)
		wheels.append(wheel)
		var r:=3.09+i*.089
		var tint:=["#53899b","#b58348"][i] as String
		instrument.ring(wheel,Vector3(0,.997,0),r,.037,tint)
		for j in 36:
			var a:=j*TAU/36
			var tick:MeshInstance3D=room.Art.box(wheel,Vector3(sin(a)*r,1.032,cos(a)*r),Vector3(.025,.015,.051),"#ffe4a5")
			tick.rotation.y=a
			if j%6==0:
				tick.mesh.size=Vector3(.074,.019,.074)
				tick.rotation.y+=PI/4
	ui.game=self
	get_viewport().size_changed.connect(fit)
	fit()
	refresh()

func fit() -> void:
	var viewport:=get_viewport().get_visible_rect().size
	var factor:=minf(viewport.x/1600.,viewport.y/900.)
	ui.scale=Vector2.ONE*factor
	ui.position=(viewport-Vector2(1600,900)*factor)*.5
	var center:=Vector3(0,2.05,0)
	camera.position=center+Vector3(0,sin(.275),cos(.275))*12.34
	camera.look_at(center)
	camera.fov=rad_to_deg(2.*atan(tan(deg_to_rad(15.5))*maxf(1.,1600./900./viewport.aspect())))
	ui.queue_redraw()

func reset() -> void:
	bed_yaw=.27
	study_yaw=-.38
	base_yaw=0.
	phase=.25
	target=phase
	page=Page.SEARCH
	hint=0
	open=false
	drag=""
	turning=false
	selected=0
	sound.silence()
	refresh()

func project(node:Node3D) -> Vector2:
	return ui.get_global_transform().affine_inverse()*camera.unproject_position(node.global_position)

func refresh() -> void:
	var was_lit:bool=room.illuminated
	room.show_at(phase,bed_yaw,study_yaw,base_yaw)
	if not was_lit and room.illuminated and page==Page.SEARCH:
		sound.pickup.play()
	can_take=room.illuminated and page==Page.SEARCH and cos(bed_yaw+room.target.rotation.y)>.23
	instrument.dial.rotation.y=base_yaw
	wheels[0].rotation.y=bed_yaw
	wheels[1].rotation.y=study_yaw
	instrument.set_phase(phase)
	ui.queue_redraw()

func turn(which:int, amount:float) -> void:
	if which<=0: bed_yaw=wrapf(bed_yaw+amount,-PI,PI)
	if which>=0: study_yaw=wrapf(study_yaw+amount,-PI,PI)
	if which==0: base_yaw=wrapf(base_yaw+amount,-PI,PI)
	sound.rotate_by(amount)
	turning=true
	refresh()

func finish_turn(magnet:=true) -> void:
	if magnet and selected!=0 and room.error<.103:
		if selected==1:study_yaw=bed_yaw
		else:bed_yaw=study_yaw
		refresh()
	turning=false
	sound.release()

func toggle_book() -> void:
	open=not open
	drag=""
	sound.release()
	ui.queue_redraw()

func _process(delta:float) -> void:
	elapsed+=delta
	if open:
		var p:Vector2=ui.get_local_mouse_position()
		var clickable:bool=ui.close_button.has_point(p) or (page==Page.CARRY and ui.chart_area.has_point(p))
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if clickable else Input.CURSOR_ARROW)
		return
	var change:=float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q))
	if change: target=fposmod(target+change*delta*.16,1.)
	var spin:=Input.get_axis("ui_left","ui_right")
	if spin!=0 and drag=="":turn(selected,spin*delta*1.14)
	if target!=phase:
		var diff:=wrapf(target-phase,-.5,.5)
		var step:=diff*(1.-exp(-delta*18.))
		phase=target if absf(diff)<.00012 else fposmod(phase+step,1.)
		sound.rotate_by(step*TAU)
		turning=true
		refresh()
	elif turning and drag=="" and spin==0:
		finish_turn(false)
	if can_take or page==Page.CARRY: ui.queue_redraw()
	var hover:bool=ui.hovering(ui.get_local_mouse_position())
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hover else Input.CURSOR_ARROW)

func _input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_R: reset()
			KEY_B: toggle_book()
			KEY_H:
				if not open:ui.next_hint()
			KEY_ESCAPE:
				if open:toggle_book()
				else:
					hint=0
					ui.queue_redraw()
			KEY_1,KEY_2,KEY_3:
				selected=[-1,1,0][event.keycode-KEY_1]
				ui.queue_redraw()
	if event is InputEventMouseMotion and drag!="" and not open:
		var p:Vector2=ui.get_global_transform().affine_inverse()*event.position
		if not moved and down.distance_to(p)<3.:return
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
		if button!=pressed:return
		if drag=="spin":finish_turn(moved)
		if drag=="moon" and not moved and button==MOUSE_BUTTON_LEFT:target=fposmod(target+.125,1.)
		drag=""
		ui.queue_redraw()
		return
	if open:
		if button==MOUSE_BUTTON_LEFT:
			if ui.chart_area.has_point(p) and page==Page.CARRY:
				page=Page.COMPLETE
				sound.pickup.play()
				ui.queue_redraw()
			elif ui.close_button.has_point(p) or not ui.spread.has_point(p):toggle_book()
		return
	if button in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		target=fposmod(target+(.0125 if button==MOUSE_BUTTON_WHEEL_UP else -.0125)*event.factor,1.)
		return
	if drag!="":return
	pressed=button
	down=p
	moved=false
	if button==MOUSE_BUTTON_RIGHT:drag="moon"
	if button!=MOUSE_BUTTON_LEFT:return
	if ui.book.has_point(p):toggle_book()
	elif ui.help_button.has_point(p) and page==Page.SEARCH and not can_take:ui.next_hint()
	elif ui.track.has_point(p):
		drag="slider"
		target=ui.slider_phase(p.x)
		var tick:=snappedf(target,.125)
		if absf(tick-target)<.035:target=tick
	elif p.distance_to(project(instrument.crown))<60 or p.distance_to(project(instrument.hand))<28:
		drag="moon"
	elif can_take and p.distance_to(project(room.star))<58:
		page=Page.CARRY
		flight_start=project(room.star)
		taken_at=elapsed
		sound.pickup.play()
		hint=0
		refresh()
	else:
		var pick:int=ui.handle_at(p)
		if event.shift_pressed: selected=0
		elif pick!=2:selected=pick
		else:selected=room.side_at(camera,event.position)
		drag="spin"
		ui.queue_redraw()

func _notification(what:int) -> void:
	if what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		drag=""
		if is_node_ready():sound.release()

func _exit_tree() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
