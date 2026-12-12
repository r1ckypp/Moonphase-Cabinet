extends "res://campaign/mechanism.gd"

const JOIN:=Vector3(0,.812,1.074)
const BASE_MODEL=preload("res://models/props/base.glb")
const DANCER_MODEL=preload("res://models/props/dancer.glb")
var good_ends:Array[Node3D]=[]
var cracks:Array[Node3D]=[]
var key:Node3D
var dancer:Node3D
var drum:Node3D
var gears:Array[Node3D]=[]
var coupling:MeshInstance3D
var seated:=false
var trimmed:=false
var player:=AudioStreamPlayer.new()
var lights:Array[MeshInstance3D]=[]

func build() -> void:
	wainscot(today,"#577989","#593545")
	wainscot(past,"#784b4c","#412937")
	chart(today,.638,0)
	chart(past,-.72,2)
	model(on_wall(today,-.363),ARCH,Vector3(0,.65,-1.761),.925)
	model(on_wall(past,.396),ARCH,Vector3(0,.65,-1.761),.913)
	model(today,LEAVES,Vector3(-1.76,.05,-.126),.773)
	model(today,preload("res://models/rooms/bedside.glb"),Vector3(-1.01,.051,-.998),.824,.623)
	model(today,BOOK,Vector3(-1.039,.992,-.932),.43,.486)
	model(past,preload("res://models/workshop/cabinet.glb"),Vector3(.753,.051,-1.056),.429,-.549)
	model(past,preload("res://models/workshop/lantern.glb"),Vector3(1.215,1.191,-.815),.411)
	model(past,preload("res://models/workshop/scope.glb"),Vector3(.417,1.218,-1.224),.398,-.51)
	model(past,VINE,Vector3(1.76,.051,-.216),.58)
	for group in [today,past]:
		var sign_x:int=1 if group==past else -1
		var body:=marker(group,JOIN)
		model(body,BASE_MODEL,Vector3(0,-.72,0),1.)
		wire(body,Vector3(sign_x*.071,0,0),Vector3(sign_x*.941,0,0),.057,GOLD)
		var end:=marker(body,Vector3(sign_x*.13,0,0))
		good_ends.append(end)
		var bearing:=Art.cylinder(end,Vector3.ZERO,.139,.095,BRASS)
		bearing.rotation.z=PI/2
		lights.append(bearing)
		# Each complete era has a visibly fractured, unusable half on the far side.
		var bad:=marker(body,Vector3(-sign_x*.224,0,0))
		cracks.append(bad)
		var broken:=Art.cylinder(bad,Vector3(-sign_x*.38,.009,0),.171,.879,"#5e4750")
		broken.rotation.z=1.353
		for j in 4:
			var scar:=Art.box(bad,Vector3(-sign_x*(j*.164+.044),.124,.12),Vector3(.051,.076,.166),"#f46854")
			scar.rotation.y=.63 if j%2 else -.63
			scar.set_meta("bright",Color(1.863,.287,.142))
		if group==past:build_motor(body)
		else:build_drum(body)
	add_child(player)
	player.stream=melody()

func after_build() -> void:
	coupling=Art.cylinder(optics,Vector3.ZERO,.071,1.,GOLD)

func cog(parent:Node3D,x:float,y:float,z:float,r:float) -> void:
	var pivot:=marker(parent,Vector3(x,y,z))
	gears.append(pivot)
	Art.cylinder(pivot,Vector3.ZERO,r,.071,BRASS).rotation.x=PI/2
	Art.cylinder(pivot,Vector3(0,0,.042),r*.716,.034,NIGHT).rotation.x=PI/2
	Art.cylinder(pivot,Vector3(0,0,.077),r*.267,.036,GOLD).rotation.x=PI/2
	for i in 12:
		var a:=i*PI/6
		Art.box(pivot,Vector3(r*sin(a),r*cos(a),0),Vector3(r*.187,r*.255,.069),GOLD).rotation.z=-a
		if i<3:Art.box(pivot,Vector3(0,0,.064),Vector3(r*.114,1.44*r,.02),BRASS).rotation.z=2*a

func build_motor(body:Node3D) -> void:
	Art.box(body,Vector3(.921,.109,-.128),Vector3(1.171,.49,.662),"#413343")
	Art.box(body,Vector3(.921,.377,-.128),Vector3(1.194,.052,.711),GOLD)
	cog(body,.684,.168,.258,.286)
	cog(body,1.198,.065,.264,.202)
	key=marker(body,Vector3(1.026,.531,-.133))
	star=key
	Art.cylinder(key,Vector3.ZERO,.045,.337,BRASS)
	for s in [-1,1]:
		var loop:=MeshInstance3D.new()
		var torus:=TorusMesh.new()
		torus.inner_radius=.101
		torus.outer_radius=.159
		torus.rings=32
		torus.ring_segments=8
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(GOLD)
		torus.material=mat
		loop.mesh=torus
		key.add_child(loop)
		loop.rotation.x=PI/2
		loop.position=Vector3(.152*s,.183,0)

func build_drum(body:Node3D) -> void:
	drum=marker(body,Vector3(-.646,.132,.224))
	Art.cylinder(drum,Vector3.ZERO,.193,.712,BRASS).rotation.z=PI/2
	for i in 16:
		var a:=i*TAU/16.
		ball(drum,Vector3(.284*sin(i*1.71),.196*cos(a),.196*sin(a)),Vector3.ONE*.069,GOLD)
	for i in 9:
		Art.box(body,Vector3(-.941+.069*i,-.094,.37),Vector3(.041,.056,.342),"#ffffcc").rotation.x=.166
	for part in [[.03,.305,.33,NIGHT],[.208,.329,.066,BRASS],[.274,.289,.073,WOOD]]:
		Art.cylinder(body,Vector3(-1.289,part[0],-.08),part[1],part[2],part[3])
	dancer=marker(body,Vector3(-1.289,.318,-.08))
	model(dancer,DANCER_MODEL,Vector3.ZERO,1.)

func melody() -> AudioStreamWAV:
	var tune:=AudioStreamWAV.new()
	tune.format=AudioStreamWAV.FORMAT_16_BITS
	tune.mix_rate=24000
	var data:=PackedByteArray()
	data.resize(24000*4*2)
	for i in 96000:
		var t:=float(i)/24000.
		var sample:=0.
		for j in 9:
			var age:=t-j*.327
			if age<0. or age>1.34:continue
			var a:float=[659,784,988,1175,1047,784,659,587,523][j]*TAU*age
			sample+=(sin(a)+.32*sin(a*2.01)+.126*sin(a*4.02))*exp(-age*4.88)*smoothstep(0.,.009,age)
		data.encode_s16(i*2,roundi(sample*9500))
	tune.data=data
	return tune

func set_volume(level:float) -> void:
	player.volume_linear=level*.63

func evaluate(_fraction:float) -> void:
	seated=aligned and facing(today) and facing(past)
	trimmed=signed(good_ends[0])<-.039 and signed(good_ends[1])>.039 and signed(cracks[0])>.087 and signed(cracks[1])<-.087
	illuminated=seated and trimmed
	coupling.visible=illuminated
	if illuminated:
		var a:=good_ends[0].global_position
		var b:=good_ends[1].global_position
		coupling.global_position=(a+b)*.5
		coupling.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
		coupling.scale.y=a.distance_to(b)
	for bearing in lights:glow(bearing,Color(.33,1.67,1.4) if seated else Color(BRASS))
	if not seated:feedback="转动两侧，让两个铜箍对上。"
	elif not trimmed:feedback="铜箍对齐了，金线还没入缝。"
	else:feedback="发条已经咬合。"

func activate() -> void:
	super.activate()
	player.play()

func animate(delta:float) -> void:
	if not activated:return
	var v:=delta*maxf(0.,1.-smoothstep(3.,4.1,opened))
	gears[0].rotation.z+=v*3.
	gears[1].rotation.z-=v*4.24
	key.rotation.y+=v*4.75
	dancer.rotation.y-=v*3.39
	drum.rotation.x+=v*4.1
