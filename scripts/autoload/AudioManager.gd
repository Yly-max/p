extends Node
## 全局音效管理：所有音效在启动时用代码合成，不依赖外部音频文件。

const SAMPLE_RATE := 22050
const PLAYER_POOL_SIZE := 8

var muted := false
var bgm_enabled := true
var _streams: Dictionary = {}
var _bgm_streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _bgm_player: AudioStreamPlayer
var _next_player := 0
var _noise_state := 987654321


func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_build_streams()
	for i in range(PLAYER_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Master"
	_bgm_player.volume_db = -20.0
	add_child(_bgm_player)
	play_bgm("main")


func play_bgm(name: String) -> void:
	if _bgm_player == null or not bgm_enabled or not _bgm_streams.has(name):
		return
	if _bgm_player.stream == _bgm_streams[name] and _bgm_player.playing:
		return
	_bgm_player.stream = _bgm_streams[name]
	_bgm_player.play()


func stop_bgm() -> void:
	if _bgm_player != null:
		_bgm_player.stop()


func set_bgm_enabled(enabled: bool) -> void:
	bgm_enabled = enabled
	if _bgm_player == null:
		return
	if enabled:
		play_bgm("main")
	else:
		stop_bgm()


func play_sfx(sfx_name: String, volume_db: float = -9.0, pitch: float = 1.0) -> void:
	if muted or _players.is_empty():
		return
	if not _streams.has(sfx_name):
		return
	var p := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stream = _streams[sfx_name]
	p.volume_db = volume_db
	p.pitch_scale = pitch
	p.play()


func _build_streams() -> void:
	_streams["jump"] = _make_tone(420.0, 760.0, 0.11, "square", 0.20, 1.3)
	_streams["land"] = _make_tone(190.0, 90.0, 0.07, "triangle", 0.28, 1.6)
	_streams["collect"] = _make_sequence([880.0, 1174.66, 1567.98], 0.055, "triangle", 0.30)
	_streams["spring"] = _make_tone(300.0, 980.0, 0.18, "square", 0.20, 1.1)
	_streams["break"] = _make_tone(300.0, 70.0, 0.16, "noise", 0.26, 1.5)
	_streams["crack"] = _make_tone(170.0, 130.0, 0.06, "noise", 0.14, 1.0)
	_streams["death"] = _make_tone(380.0, 70.0, 0.30, "square", 0.22, 1.2)
	_streams["checkpoint"] = _make_sequence([659.25, 987.77], 0.08, "triangle", 0.30)
	_streams["win"] = _make_sequence([523.25, 659.25, 783.99, 1046.5], 0.095, "triangle", 0.32)
	_streams["click"] = _make_tone(700.0, 620.0, 0.04, "triangle", 0.20, 1.0)
	_streams["star"] = _make_sequence([987.77, 1318.51], 0.07, "triangle", 0.28)
	_streams["whisper"] = _make_sequence([523.25, 659.25, 783.99], 0.09, "sine", 0.20)
	_streams["chapter"] = _make_sequence([440.0, 554.37, 659.25, 880.0], 0.11, "triangle", 0.26)
	_streams["daily"] = _make_sequence([659.25, 880.0, 1174.66], 0.07, "triangle", 0.26)
	_streams["portal"] = _make_tone(280.0, 1250.0, 0.16, "sine", 0.22, 1.0)
	_streams["switch"] = _make_tone(520.0, 780.0, 0.09, "square", 0.18, 1.2)

	# 轻量方波循环 BGM：16 个四分音符，约 4 秒，低音量不干扰音效
	var melody := [523.25, 659.25, 783.99, 659.25, 587.33, 698.46, 880.0, 698.46,
		523.25, 659.25, 783.99, 1046.5, 880.0, 783.99, 659.25, 587.33]
	_bgm_streams["main"] = _make_loop(melody, 0.25, "square", 0.10)
	var calm := [392.0, 523.25, 659.25, 523.25, 440.0, 587.33, 698.46, 587.33]
	_bgm_streams["calm"] = _make_loop(calm, 0.34, "triangle", 0.09)


func _make_stream(data: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream


func _next_noise() -> float:
	_noise_state = (_noise_state * 1103515245 + 12345) & 0x7FFFFFFF
	return (float(_noise_state) / float(0x3FFFFFFF)) - 1.0


func _wave_sample(wave: String, phase: float) -> float:
	match wave:
		"square":
			return 1.0 if sin(phase) >= 0.0 else -1.0
		"triangle":
			return (2.0 / PI) * asin(sin(phase))
		"noise":
			return _next_noise()
		_:
			return sin(phase)


func _make_tone(freq_start: float, freq_end: float, duration: float, wave: String = "square", volume: float = 0.25, decay: float = 1.0) -> AudioStreamWAV:
	var count := maxi(1, int(SAMPLE_RATE * duration))
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var freq := lerpf(freq_start, freq_end, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var s := _wave_sample(wave, phase)
		var attack := minf(1.0, float(i) / 100.0)
		var env := attack * pow(1.0 - t, decay)
		var sample := clampf(s * env * volume, -1.0, 1.0)
		data.encode_s16(i * 2, int(round(sample * 32767.0)))
	return _make_stream(data)


func _make_sequence(freqs: Array, note_length: float, wave: String, volume: float) -> AudioStreamWAV:
	var count_per := maxi(1, int(SAMPLE_RATE * note_length))
	var total := count_per * freqs.size()
	var data := PackedByteArray()
	data.resize(total * 2)
	var phase := 0.0
	for n in range(freqs.size()):
		var freq: float = float(freqs[n])
		for i in range(count_per):
			var t := float(i) / float(count_per)
			phase += TAU * freq / float(SAMPLE_RATE)
			var s := _wave_sample(wave, phase)
			var attack := minf(1.0, float(i) / 60.0)
			var env := attack * pow(1.0 - t, 1.2)
			var sample := clampf(s * env * volume, -1.0, 1.0)
			var idx := (n * count_per + i) * 2
			data.encode_s16(idx, int(round(sample * 32767.0)))
	return _make_stream(data)


func _make_loop(freqs: Array, note_length: float, wave: String, volume: float) -> AudioStreamWAV:
	var stream := _make_sequence(freqs, note_length, wave, volume)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(SAMPLE_RATE * note_length) * freqs.size()
	return stream
