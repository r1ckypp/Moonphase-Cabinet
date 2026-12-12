extends Node3D

const Art = preload("res://scripts/shapes.gd")
const GOLD := "#dfa85d"
const BRASS := "#986131"
const ENAMEL := "#213b4a"
var dial := Node3D.new()
var moon := ShaderMaterial.new()
var crown := Node3D.new()
var hand := Node3D.new()

func _ready() -> void:
	light(Vector3(-4.8,7.4,4.2), "#ffe9cb", 6, 13, true)
	light(Vector3(4.1,5.7,-1.3), "#bfd6ff", 4, 10, true)
	light(Vector3(-4,3.7,-2.4), "#f5daaf", 1.25, 4, false)
	var rotor := preload("res://models/case/rotor.glb").instantiate()
	add_child(rotor)
	rotor.scale = Vector3(1.55, .9, 1.55)
	rotor.position.y = .48
	add_child(dial)
	Art.cylinder(dial, Vector3(0,.865,0), 3.18,.20, ENAMEL)
	Art.cylinder(dial, Vector3(0,.964,0), 3.1,.065,"#634332")
	for height in [.77,.949]:
		ring(self, Vector3(0,height,0),3.17,.027,GOLD)
	for i in 120:
		var a := i * TAU/120
		var tick := Art.box(dial,Vector3(sin(a)*3.18,.862,cos(a)*3.18),
			Vector3(.023,.114 if i%5==0 else .048,.014),GOLD)
		tick.rotation.y = a
		if i%10 == 0:
			tick.rotation.z = PI/4
			tick.mesh.size = Vector3(.078,.078,.022)
	var shell := MeshInstance3D.new()
	var globe := SphereMesh.new()
	globe.radius = 3.21
	globe.height = 6.42
	globe.radial_segments = 128
	globe.rings = 64
	shell.mesh = globe
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://experiments/phase/glass.gdshader")
	shell.material_override = mat
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shell)
	shell.position.y = 1.39
	# The meridian runs behind the room, between the two brass bearings.
	for j in 2:
		var segments := 84
		var radius := 3.34 + j*.14
		for i in segments:
			var a := PI*(i+.5)/segments
			var p := Vector3(cos(a),sin(a)*.985,-sin(a)*.173)*radius + Vector3.UP*1.03
			var link := Art.box(self,p,Vector3(.052 if j==0 else .018,.132,.065),BRASS if j==0 else GOLD)
			link.rotation = Vector3(-.174,0,a)
	for i in 49:
		var a := PI*i/48.
		var pin := Art.box(self,meridian(a),Vector3(.104 if i%6==0 else .046,.022,.029),GOLD)
		pin.rotation = Vector3(-.174,0,a)
	add_child(hand)
	var bead := Art.cylinder(hand,Vector3.ZERO,.145,.088,BRASS)
	bead.rotation.x = PI/2
	ring(hand,Vector3(0,0,.047),.122,.014,GOLD).rotation.x = PI/2
	var jewel := Art.cylinder(hand,Vector3(0,0,.052),.104,.031,"#447682")
	jewel.rotation.x = PI/2
	for i in 2:
		var ray := Art.box(hand,Vector3(0,0,.075),Vector3(.034,.154,.01),GOLD)
		ray.rotation.z = PI/4+i*PI/2
	for side in [-1,1]:
		for i in 3:
			Art.cylinder(self,Vector3(3.27*side,.74+i*.13,0),.27-.055*i,.15,[BRASS,ENAMEL,GOLD][i])
		Art.box(self,Vector3(3.26*side,.59,0),Vector3(.64,.21,.39),ENAMEL)
	Art.box(self,Vector3(0,4.435,.211),Vector3(.103,.09,1.407),GOLD)
	add_child(crown)
	crown.position = Vector3(0,4.54,.98)
	crown.rotation.x = -.085
	var mount := Art.cylinder(crown,Vector3.ZERO,.436,.117,ENAMEL)
	mount.rotation.x = PI/2
	for r in [.375,.435]:
		ring(crown,Vector3(0,0,.066),r,.022,GOLD).rotation.x = PI/2
	var disk := MeshInstance3D.new()
	disk.mesh = QuadMesh.new()
	disk.mesh.size = Vector2(.72,.72)
	moon.shader = preload("res://experiments/phase/moon.gdshader")
	disk.material_override = moon
	crown.add_child(disk)
	disk.position.z = .076

func meridian(angle: float) -> Vector3:
	return Vector3(cos(angle),sin(angle)*.985,-sin(angle)*.173)*3.41+Vector3(0,1.03,.09)

func set_phase(phase: float) -> void:
	moon.set_shader_parameter("angle",TAU*phase)
	hand.position = meridian(PI*(1.-phase))+Vector3(0,0,.047)
	hand.rotation.z = -phase*PI

func ring(parent: Node3D, pos: Vector3, radius: float, width: float, color: String) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-width
	mesh.outer_radius = radius+width
	mesh.rings = 128
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	mat.metallic = .42
	mat.roughness = .28
	mesh.material = mat
	var obj := MeshInstance3D.new()
	parent.add_child(obj)
	obj.mesh = mesh
	obj.position = pos
	return obj

func light(pos: Vector3, color: String, energy: float, reach: float, shadows: bool) -> void:
	var lamp := OmniLight3D.new()
	add_child(lamp)
	lamp.position = pos
	lamp.light_color = Color(color)
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.omni_attenuation = .74
	lamp.shadow_enabled = shadows
