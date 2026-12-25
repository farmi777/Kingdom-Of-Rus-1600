gdscript
class_name SoundFX
extends RefCounted

static func play_tone(parent: Node, freq_start: float, freq_end: float, duration: float, volume_db: float = -10.0, noise_mix: float = 0.0) -> void:
	var player := AudioStreamPlayer.new()
	var stream := AudioStreamWAV.new()
	var sample_rate := 22050
	stream.mix_rate = sample_rate
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.stereo = false

	var total_samples := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(total_samples * 2)

	var phase := 0.0
	for i in range(total_samples):
		var t := float(i) / float(total_samples)
		var freq := lerpf(freq_start, freq_end, t)
		phase += (TAU * freq) / float(sample_rate)
		var env := pow(1.0 - t, 1.8)
		var wave := sin(phase) * (1.0 - noise_mix) + randf_range(-1.0, 1.0) * noise_mix
		var sample_val := int(clampf(wave * env, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample_val)

	stream.data = data
	player.stream = stream
	player.volume_db = volume_db
	parent.add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

static func play_swing(parent: Node) -> void:
	play_tone(parent, 520.0, 140.0, 0.11, -14.0, 0.55)

static func play_hit(parent: Node) -> void:
	play_tone(parent, 190.0, 55.0, 0.16, -8.0, 0.45)

static func play_parry_bell(parent: Node) -> void:
	play_tone(parent, 980.0, 960.0, 0.45, -7.0, 0.05)
	play_tone(parent, 1470.0, 1450.0, 0.35, -11.0, 0.0)
