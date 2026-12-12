extends Node

const RATE := 24000
const TOOTH := TAU / 48.0
var bearing := AudioStreamPlayer.new()
var pawl := AudioStreamPlayer.new()
var latch := AudioStreamPlayer.new()
var pickup := AudioStreamPlayer.new()
var amount := 0.0
var pending := 0.0
var remainder := 0.0
var quiet := 0.0
var cooldown := 0.0
var speed := 0.0
var gain := 0.0
var level := 0.75
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 374
	for player in [bearing,pawl,latch,pickup]:
		add_child(player)
	bearing.stream = sample(1.0,rolling,true)
	pawl.stream = sample(0.088,click)
	pawl.max_polyphony = 3
	latch.stream = sample(0.21,engage)
	pickup.stream = sample(0.80,collect)
	pickup.max_polyphony = 2

func sample(seconds: float, waveform: Callable, loop := false) -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = RATE
	var count := roundi(RATE*seconds)
	var data := PackedByteArray()
	data.resize(2*count)
	for i in count:
		var value: float = waveform.call(float(i)/RATE)
		data.encode_s16(2*i,roundi(clampf(value,-1,1)*32000))
	sound.data = data
	if loop:
		sound.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sound.loop_end = count
	return sound

var rumble := 0.0
var scrape := 0.0
func rolling(t: float) -> float:
	var noise := rng.randf_range(-1,1)
	rumble = lerpf(rumble,noise,0.063)
	scrape = lerpf(scrape,noise,0.28)
	var texture := (0.91*rumble+0.14*scrape)*smoothstep(0,0.012,minf(t,1-t))
	return (texture+0.084*sin(TAU*108*t)+0.035*sin(TAU*217*t))*(0.82+0.18*cos(TAU*14*t))

func click(t: float) -> float:
	var strike := rng.randf_range(-1,1)*exp(-t*530)
	var metal := 0.31*sin(TAU*1260*t)+0.23*sin(TAU*2184*t)
	return strike*0.54+metal*exp(-t*115)+0.35*sin(TAU*416*t)*exp(-t*160)

func engage(t: float) -> float:
	var catch := maxf(0,t-0.028)
	return 0.56*click(t)+0.45*sin(TAU*184*catch)*exp(-catch*42)+0.15*sin(TAU*692*catch)*exp(-catch*59)

func collect(t: float) -> float:
	var value := 0.0
	for i in 3:
		var age := t-i*0.072
		if age<0: break
		var phase: float = TAU*[523.25,659.25,1046.5][i]*age
		var tone := sin(phase)+0.23*sin(2.006*phase)+0.10*sin(3.04*phase)
		value += 0.37*tone*smoothstep(0,0.005,age)*exp(-age*8.7)
	return value

func set_level(value: float) -> void:
	level = value
	pickup.volume_linear = level*0.42
	pawl.volume_linear = level*0.31
	latch.volume_linear = level*0.35
	bearing.volume_linear = level*gain

func rotate_by(radians: float) -> void:
	pending += absf(radians)
	amount += absf(radians)

func release() -> void:
	if amount >= TOOTH*0.5:
		latch.play()
	amount = 0.0
	quiet = 1.0

func silence() -> void:
	for player in [bearing,pawl,latch,pickup]:
		player.stop()
	amount = 0.0
	pending = 0.0
	gain = 0.0
	speed = 0.0
	remainder = 0.0

func _process(delta: float) -> void:
	cooldown -= delta
	quiet += delta
	if pending>0:
		quiet = 0.0
		remainder += pending
		speed = lerpf(speed,minf(10.0,pending/maxf(delta,0.001)),0.44)
		pending = 0.0
		if remainder>=TOOTH and cooldown<=0:
			remainder = fmod(remainder,TOOTH)
			pawl.pitch_scale = rng.randf_range(0.91,1.09)+0.018*speed
			pawl.play()
			cooldown = 0.042
		if not bearing.playing:
			bearing.volume_linear = 0
			bearing.play()
	if quiet>0.042:
		speed = move_toward(speed,0,delta*90)
	gain = lerpf(gain,0.29*sqrt(speed/10),1-exp(-delta*31))
	bearing.pitch_scale = 0.67+speed*0.091
	bearing.volume_linear = gain*level
	if quiet>0.25 and bearing.playing:
		bearing.stop()
