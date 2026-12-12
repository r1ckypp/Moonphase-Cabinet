extends Node3D

const PERIODS := [60.0,-35.0,22.0]
const TILTS := [1.30,0.55,-0.74]
const BEARINGS := [0.25,-0.68,0.94]
const RADII := [1.035,0.865,0.700]
var hoops: Array[Node3D] = []
var sphere := Node3D.new()
var orbit := Node3D.new()
var enamel := ShaderMaterial.new()
var brass := StandardMaterial3D.new()
var trim := StandardMaterial3D.new()
var patina := StandardMaterial3D.new()
var pearl := StandardMaterial3D.new()
var time := 0.0
var speed := 1.0

func _ready() -> void:
	brass.albedo_color = Color("#b0783c")
	brass.metallic = 0.72
	brass.roughness = 0.35
	trim.albedo_color = Color("#f3c378")
	trim.metallic = 0.61
	trim.roughness = 0.26
	patina.albedo_color = Color("#3c2923")
	patina.metallic = 0.48
	pearl.albedo_color = Color("#ffe6a6")
	pearl.emission_enabled = true
	pearl.emission = Color("#ffcd81")
	pearl.emission_energy_multiplier = 0.76
	enamel.shader = preload("res://shaders/celestial_globe.gdshader")
	# All pivots share the instrument's center, above the stationary pedestal.
	var center := Node3D.new()
	add_child(center)
	center.position.y = 1.115
	rod(center,Vector3(0,-0.81,0),0.046,0.68,brass)
	# Connect the original winding knob to the fixed hub.
	var shaft := CylinderMesh.new()
	shaft.top_radius = 0.027
	shaft.bottom_radius = 0.027
	shaft.height = 0.46
	var winding_key := part(self,shaft,Vector3(0.22,0,0.055),brass)
	winding_key.quaternion = Quaternion(Vector3.UP,Vector3(4,0,1).normalized())
	orb(center,Vector3(0,-1.035,0),0.114,trim)
	for i in RADII.size():
		var hoop := Node3D.new()
		center.add_child(hoop)
		hoops.append(hoop)
		make_band(hoop,RADII[i],0.112-i*0.018,i)
	center.add_child(sphere)
	orb(sphere,Vector3.ZERO,0.49,enamel)
	rod(sphere,Vector3.ZERO,0.028,1.185,trim)
	for sign_y in [-1,1]:
		orb(sphere,Vector3(0,sign_y*0.495,0),0.074,brass)
		orb(sphere,Vector3(0,sign_y*0.593,0),0.038,trim)
	rail(sphere,0.492,0.013,0,trim)
	add_stars()
	center.add_child(orbit)
	orb(orbit,Vector3(0.948,0,0),0.039,pearl)
	_process(0.0)

func part(parent: Node3D, mesh: Mesh, at: Vector3, material: Material) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = mesh
	obj.material_override = material
	parent.add_child(obj)
	obj.position = at
	return obj

func orb(parent: Node3D, at: Vector3, radius: float, material: Material) -> void:
	var ball := SphereMesh.new()
	ball.radius = radius
	ball.height = radius*2
	ball.radial_segments = 40 if radius>0.3 else 12
	ball.rings = 20 if radius>0.3 else 6
	part(parent,ball,at,material)

func rod(parent: Node3D, at: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	part(parent,mesh,at,material)

func rail(parent: Node3D, radius: float, thickness: float, y: float, material: Material) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-thickness
	mesh.outer_radius = radius+thickness
	mesh.rings = 96
	mesh.ring_segments = 8
	part(parent,mesh,Vector3.UP*y,material)

func make_band(parent: Node3D, radius: float, width: float, index: int) -> void:
	var strip := CylinderMesh.new()
	strip.radial_segments = 96
	strip.top_radius = radius
	strip.bottom_radius = radius
	strip.height = width
	strip.cap_top = false
	strip.cap_bottom = false
	part(parent,strip,Vector3.ZERO,brass)
	var inner := strip.duplicate() as CylinderMesh
	inner.flip_faces = true
	part(parent,inner,Vector3.ZERO,patina)
	for side in [-1,1]:
		rail(parent,radius,0.015,side*width/2,trim)
	# Batch the scale divisions into a single mesh for each ring.
	var marks := MultiMesh.new()
	marks.transform_format = MultiMesh.TRANSFORM_3D
	marks.mesh = BoxMesh.new()
	marks.instance_count = 72
	for i in marks.instance_count:
		var yaw := Basis(Vector3.UP,TAU*i/marks.instance_count)
		var major := i%6==0
		var size := Vector3(0.022 if major else 0.012,width*(0.81 if major else 0.35),0.012)
		marks.set_instance_transform(i,Transform3D(yaw*Basis.from_scale(size),yaw.z*radius))
	var scale_marks := MultiMeshInstance3D.new()
	parent.add_child(scale_marks)
	scale_marks.multimesh = marks
	scale_marks.material_override = trim if index==1 else patina
	for sign_x in [-1,1]:
		var at: Vector3 = Vector3.RIGHT*sign_x*radius
		orb(parent,at,0.082 if index==0 else 0.054,brass)
		if index==0:
			orb(parent,at*1.068,0.044,trim)

func add_stars() -> void:
	var points := [Vector3(-0.61,0.37,0.7),Vector3(-0.34,0.12,0.92),Vector3(-0.01,0.29,0.96),Vector3(0.34,0.21,0.92),Vector3(0.58,0.49,0.64)]
	var previous := Vector3.ZERO
	for direction: Vector3 in points:
		var at := direction.normalized()*0.5
		orb(sphere,at,0.022,pearl)
		if previous!=Vector3.ZERO:
			var beam := CylinderMesh.new()
			beam.top_radius = 0.006
			beam.bottom_radius = 0.006
			beam.height = previous.distance_to(at)
			var link := part(sphere,beam,(previous+at)/2,trim)
			link.quaternion = Quaternion(Vector3.UP,(at-previous).normalized())
		previous = at

func _process(delta: float) -> void:
	time += delta*speed
	for i in hoops.size():
		var angle: float = BEARINGS[i]+time*TAU/PERIODS[i]
		hoops[i].basis = Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,TILTS[i])
	sphere.basis = Basis(Vector3.BACK,-0.34)*Basis(Vector3.UP,time*TAU/15)
	orbit.basis = Basis(Vector3.RIGHT,0.32)*Basis(Vector3.UP,time*TAU/12)
	enamel.set_shader_parameter("pulse",0.5+0.5*sin(time*TAU/5.2))
