extends Node
## Autoload "AudioManager": named sound hooks.
##
## Gameplay code calls AudioManager.play_sfx(&"jump") etc. A sound plays only
## if a file named <name>.ogg, .wav or .mp3 exists in SFX_DIR, so the game
## runs silently until audio is added. See audio/README.md for the names.

const SFX_DIR := "res://audio/sfx/"
const MUSIC_DIR := "res://audio/music/"
const EXTENSIONS: Array[String] = ["ogg", "wav", "mp3"]
const POOL_SIZE := 8

var sfx_volume_db := 0.0
var music_volume_db := -6.0

var _cache: Dictionary[StringName, AudioStream] = {}
var _missing: Dictionary[StringName, bool] = {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_pool.append(player)
	_music = AudioStreamPlayer.new()
	add_child(_music)
	# Loop music here so files need no Loop import setting (stop() does not emit finished).
	_music.finished.connect(_music.play)

## Plays a one-shot sound. Unknown names are ignored.
func play_sfx(sound: StringName, pitch_variation: float = 0.0) -> void:
	var stream := _find(sound, SFX_DIR)
	if stream == null:
		return
	var player := _pool[_next]
	_next = (_next + 1) % POOL_SIZE
	player.stream = stream
	player.volume_db = sfx_volume_db
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	player.play()

## Loops a track from MUSIC_DIR; does nothing if it is already playing.
func play_music(track: StringName) -> void:
	var stream := _find(track, MUSIC_DIR)
	if stream == null or (_music.playing and _music.stream == stream):
		return
	_music.stream = stream
	_music.volume_db = music_volume_db
	_music.play()

func stop_music() -> void:
	_music.stop()

func _find(sound: StringName, dir: String) -> AudioStream:
	var key := StringName(dir + sound)
	if _cache.has(key):
		return _cache[key]
	if _missing.has(key):
		return null
	for ext in EXTENSIONS:
		var path := "%s%s.%s" % [dir, sound, ext]
		if ResourceLoader.exists(path):
			var stream: AudioStream = load(path)
			_cache[key] = stream
			return stream
	_missing[key] = true
	return null
