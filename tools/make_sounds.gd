extends SceneTree
## Synthesizes the game's retro sound effects and two music loops as WAV files
## in audio/sfx/ and audio/music/ (names from audio/README.md).
##
## Run, then import so Godot picks the files up:
##   godot --headless --path . --script res://tools/make_sounds.gd
##   godot --headless --path . --import

const RATE := 22050
const ATTACK := 0.004
const RELEASE := 0.012

func _initialize() -> void:
	seed(302)  # same noise every run, so re-running does not change the files
	for dir in ["res://audio/sfx", "res://audio/music"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))

	_save("sfx/jump", _sweep(300.0, 620.0, 0.12, "pulse", 0.30))
	_save("sfx/double_jump", _sweep(480.0, 960.0, 0.12, "pulse", 0.28))
	_save("sfx/wall_jump", _cat([_sweep(220.0, 330.0, 0.04, "square", 0.25), _sweep(400.0, 700.0, 0.09, "pulse", 0.28)]))
	_save("sfx/dash", _sweep(5000.0, 800.0, 0.18, "noise", 0.30))
	_save("sfx/hit", _mix(_sweep(500.0, 70.0, 0.40, "square", 0.30), _sweep(3000.0, 400.0, 0.25, "noise", 0.25)))
	_save("sfx/fruit", _cat([_note(_freq(81), 0.05, "pulse", 0.25), _note(_freq(88), 0.12, "pulse", 0.25)]))
	_save("sfx/checkpoint", _arpeggio([72, 76, 79, 84], 0.07, "square", 0.22))
	_save("sfx/flag", _cat([_arpeggio([72, 76, 79, 84, 79, 84], 0.08, "pulse", 0.25), _note(_freq(88), 0.35, "pulse", 0.25)]))
	_save("sfx/bounce", _sweep(140.0, 760.0, 0.22, "triangle", 0.45))
	_save("sfx/stomp", _cat([_sweep(700.0, 250.0, 0.08, "square", 0.30), _sweep(1500.0, 300.0, 0.10, "noise", 0.20)]))
	_save("sfx/click", _note(1100.0, 0.035, "square", 0.18))

	_save("music/stage", _song(STAGE_MELODY, STAGE_BASS, 0.2, "pulse"))
	_save("music/menu", _song(MENU_MELODY, MENU_BASS, 0.28, "triangle"))
	quit()

# --- Music -------------------------------------------------------------------
# One entry per eighth note; -1 is a rest. Bass is one root note per bar.

const STAGE_MELODY: Array[int] = [
	72, -1, 76, 79, 76, -1, 74, 72,
	74, -1, 77, 81, 79, -1, 77, 74,
	76, -1, 79, 84, 83, -1, 79, 76,
	77, 76, 74, 72, 74, -1, -1, -1,
	72, -1, 76, 79, 81, -1, 79, 76,
	77, -1, 81, 84, 81, -1, 77, 74,
	76, 79, 77, 76, 74, 72, 71, 74,
	72, -1, 67, -1, 72, -1, -1, -1,
]
const STAGE_BASS: Array[int] = [48, 50, 52, 43, 48, 53, 55, 48]

const MENU_MELODY: Array[int] = [
	67, -1, 72, -1, 76, -1, 74, 72,
	69, -1, 72, -1, 77, -1, 76, 74,
	72, -1, 76, -1, 79, -1, 77, 76,
	74, -1, 71, -1, 67, -1, -1, -1,
]
const MENU_BASS: Array[int] = [48, 53, 48, 43]

func _song(melody: Array[int], bass: Array[int], step: float, lead: String) -> PackedFloat32Array:
	var step_len := int(step * RATE)
	var out := PackedFloat32Array()
	out.resize(step_len * melody.size())
	for i in melody.size():
		if melody[i] >= 0:
			_add(out, _note(_freq(melody[i]), step * 0.85, lead, 0.16), i * step_len)
		var root := bass[i / 8] + (12 if i % 2 == 1 else 0)
		_add(out, _note(_freq(root), step * 0.7, "triangle", 0.22), i * step_len)
	return out

# --- Synthesis ---------------------------------------------------------------

func _freq(midi: int) -> float:
	return 440.0 * pow(2.0, (midi - 69) / 12.0)

## A tone sliding from f0 to f1 Hz that fades out over its length.
func _sweep(f0: float, f1: float, seconds: float, wave: String, volume: float) -> PackedFloat32Array:
	var n := int(seconds * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	var held := 0.0
	for i in n:
		var t := float(i) / n
		var next := phase + lerpf(f0, f1, t) / RATE
		if next >= 1.0:
			held = randf_range(-1.0, 1.0)
		phase = fmod(next, 1.0)
		var sample := held if wave == "noise" else _wave(wave, phase)
		out[i] = sample * volume * (1.0 - t) * minf(1.0, i / (ATTACK * RATE))
	return out

## A fixed-pitch note that decays to 40% and has short fade-in/out ramps.
func _note(f: float, seconds: float, wave: String, volume: float) -> PackedFloat32Array:
	var n := int(seconds * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / n
		var env := lerpf(1.0, 0.4, t) * minf(1.0, i / (ATTACK * RATE)) * minf(1.0, (n - i) / (RELEASE * RATE))
		out[i] = _wave(wave, fmod(f * i / RATE, 1.0)) * volume * env
	return out

func _arpeggio(notes: Array, seconds_each: float, wave: String, volume: float) -> PackedFloat32Array:
	var parts: Array[PackedFloat32Array] = []
	for midi: int in notes:
		parts.append(_note(_freq(midi), seconds_each, wave, volume))
	return _cat(parts)

func _wave(wave: String, phase: float) -> float:
	match wave:
		"square":
			return 1.0 if phase < 0.5 else -1.0
		"pulse":
			return 1.0 if phase < 0.25 else -1.0
		"triangle":
			return 4.0 * absf(phase - 0.5) - 1.0
	return 0.0

func _cat(parts: Array[PackedFloat32Array]) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for p in parts:
		out.append_array(p)
	return out

func _mix(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	var out := a.duplicate()
	if b.size() > out.size():
		out.resize(b.size())
	_add(out, b, 0)
	return out

func _add(dst: PackedFloat32Array, src: PackedFloat32Array, offset: int) -> void:
	for i in mini(src.size(), dst.size() - offset):
		dst[offset + i] += src[i]

func _save(name: String, samples: PackedFloat32Array) -> void:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	var path := "res://audio/%s.wav" % name
	print(path, " ", "%.2fs" % (samples.size() / float(RATE)), " err=", stream.save_to_wav(path))
