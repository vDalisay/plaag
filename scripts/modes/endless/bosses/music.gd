extends RefCounted
## Cut a little wooden pipe and the catcher's rising two-finger whistle.
## The short mono samples are shared. Each hunter has just one voice.
static var sounds := {}


static func phrase(whistle: bool, strong: bool) -> AudioStreamWAV:
	var key := 2 if whistle else int(strong)
	if sounds.has(key):
		return sounds[key]
	var hz := 22050
	var steps := [840, 1260] if whistle else ([440, 523, 659, 784] if strong else [392, 494, 440])
	var beat := 0.19
	var bytes := PackedByteArray()
	bytes.resize(2 * int(hz * beat * steps.size()))
	var phase := 0.0
	for i in bytes.size() / 2:
		var t := float(i) / hz
		var u := fmod(t, beat) / beat
		phase += TAU * steps[mini(int(t / beat), steps.size() - 1)] / hz * (1.0 + 0.009 * sin(t * 34.0))
		var envelope := smoothstep(0, 0.09, u) * (1.0 - smoothstep(0.67, 1, u))
		var value := sin(phase) + 0.23 * sin(phase * 2.0) + 0.14 * sin(phase * 3.0)
		bytes.encode_s16(i * 2, roundi(value * envelope * 9500.0))
	var out := AudioStreamWAV.new()
	out.format = AudioStreamWAV.FORMAT_16_BITS
	out.mix_rate = hz
	out.data = bytes
	sounds[key] = out
	return out
