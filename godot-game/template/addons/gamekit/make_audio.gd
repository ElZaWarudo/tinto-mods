extends SceneTree
## Builds each WAV an audio spec lists from its song source:
## assets/audio/<name>.wav from assets/src/<name>.song.json. Music and sound
## effects are the same thing: a few tracks of notes played by simple waves.
## The same source always gives the same file.
##
##   godot --headless --path . --script res://addons/gamekit/make_audio.gd -- --spec <id>
##
##   {
##     "bpm": 120, "steps_per_beat": 4, "loop": true,
##     "tracks": [
##       { "wave": "square", "duty": 0.25, "volume": 0.4, "fade": 0.5,
##         "notes": ["E4:2 G4:2 B4:4", "-:4 A4:2 G4:2"] },
##       { "wave": "noise", "volume": 0.2, "fade": 1, "notes": "C8:1 -:3 C8:1 -:3" }
##     ]
##   }
##
## - A note is NAME:steps (C4, F#3, Bb5; A4 is 440 Hz). `-:steps` is a rest.
##   FROM>TO:steps slides the pitch, which is how a jump or a laser sounds.
## - `notes` is one string or a list of strings (one per bar reads well).
## - wave: square (with `duty`, 0 to 1), triangle, saw, sine or noise (the
##   note sets how bright the noise is).
## - volume 0 to 1. attack and release in seconds. fade 0 to 1: how much of
##   the note's volume is gone by its end (0 held, 1 plucked).
## - Optional "rate": samples per second, 22050 by default.
## - With "loop": true the last notes' tails continue at the start and the
##   file carries its loop points, so Godot imports it as a loop.

const NOTES := {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
const WAVES := ["square", "triangle", "saw", "sine", "noise"]


func _init() -> void:
	quit(_run())


func _run() -> int:
	var list := OS.get_cmdline_user_args()
	var at := list.find("--spec")
	if at < 0 or at + 1 >= list.size():
		printerr("make_audio: --spec <id> is missing")
		return 2
	var spec = JSON.parse_string(
		FileAccess.get_file_as_string("res://assets/specs/%s.json" % list[at + 1])
	)
	if typeof(spec) != TYPE_DICTIONARY or typeof(spec.get("files")) != TYPE_ARRAY:
		printerr("make_audio: assets/specs/%s.json is not a spec with files" % list[at + 1])
		return 1
	var failed := false
	var built := 0
	for entry in spec["files"]:
		var path := str(entry)
		var source := "assets/src/%s.song.json" % path.get_file().get_basename()
		if path.get_extension() != "wav" or not FileAccess.file_exists("res://" + source):
			printerr("make_audio: %s needs to be a .wav with its %s" % [path, source])
			failed = true
			continue
		var song = JSON.parse_string(FileAccess.get_file_as_string("res://" + source))
		if typeof(song) != TYPE_DICTIONARY:
			printerr("%s: it is not a JSON object" % source)
			failed = true
			continue
		var problems: PackedStringArray = []
		var rate := int(song.get("rate", 22050))
		var samples := _render(song, rate, problems)
		for problem in problems:
			printerr("%s: %s" % [source, problem])
		if not problems.is_empty() or samples.is_empty():
			failed = true
			continue
		if not _write_wav("res://" + path, samples, rate, song.get("loop", false) == true):
			printerr("make_audio: cannot write %s" % path)
			failed = true
			continue
		print("%s: %.2f s" % [path, float(samples.size()) / rate])
		built += 1
	# A run that stopped on an error builds nothing and must not pass.
	return 1 if failed or built == 0 else 0


## The song as samples from -1 to 1. Empty when it has problems.
func _render(song: Dictionary, rate: int, problems: PackedStringArray) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var bpm := float(song.get("bpm", 120))
	var per_beat := int(song.get("steps_per_beat", 4))
	var loop: bool = song.get("loop", false) == true
	var tracks = song.get("tracks")
	if rate < 8000 or rate > 48000 or bpm <= 0.0 or per_beat <= 0:
		problems.append("rate must be 8000 to 48000, and bpm and steps_per_beat above 0")
	if typeof(tracks) != TYPE_ARRAY or tracks.is_empty():
		problems.append("it has no tracks")
	if not problems.is_empty():
		return out
	var step := 60.0 / bpm / per_beat * rate  # samples in one step

	# Each track's notes as [first step, steps, Hz at its start, Hz at its end].
	var parsed: Array = []
	var total := 0
	for index in tracks.size():
		var notes: Array = []
		var track = tracks[index]
		if typeof(track) != TYPE_DICTIONARY or not (str(track.get("wave", "square")) in WAVES):
			problems.append("track %d: its wave must be one of %s" % [index + 1, ", ".join(WAVES)])
			parsed.append(notes)
			continue
		var written = track.get("notes", "")
		var text := ""
		if typeof(written) == TYPE_ARRAY:
			for bar in written:
				text += str(bar) + " "
		else:
			text = str(written)
		var at := 0
		for token in text.split(" ", false):
			var parts := token.split(":")
			var steps := int(parts[1]) if parts.size() == 2 else 0
			if steps <= 0:
				problems.append("track %d: «%s» is not NOTE:steps" % [index + 1, token])
				continue
			if parts[0] != "-":
				var ends := parts[0].split(">")
				var from := _hz(ends[0])
				var to := _hz(ends[ends.size() - 1])
				if ends.size() > 2 or from <= 0.0 or to <= 0.0:
					problems.append("track %d: «%s» is not a note" % [index + 1, parts[0]])
				else:
					notes.append([at, steps, from, to])
			at += steps
		total = maxi(total, at)
		parsed.append(notes)
	var length := int(round(total * step))
	if length <= 0 and problems.is_empty():
		problems.append("it has no notes")
	if not problems.is_empty():
		return out

	out.resize(length)
	out.fill(0.0)
	for index in parsed.size():
		var track: Dictionary = tracks[index]
		var wave := str(track.get("wave", "square"))
		var volume := clampf(float(track.get("volume", 0.5)), 0.0, 1.0)
		var duty := clampf(float(track.get("duty", 0.5)), 0.05, 0.95)
		var attack := maxf(float(track.get("attack", 0.005)), 0.0) * rate
		var tail := int(maxf(float(track.get("release", 0.03)), 0.0) * rate)
		var fade := clampf(float(track.get("fade", 0.0)), 0.0, 1.0)
		# Seeded, so the noise is the same on every build.
		var random := RandomNumberGenerator.new()
		random.seed = index + 1
		for note in parsed[index]:
			var begin := int(round(note[0] * step))
			var held := maxi(int(round(note[1] * step)), 1)
			var from: float = note[2]
			var to: float = note[3]
			var phase := 0.0
			var noise := 0.0
			for n in held + tail:
				var progress := minf(float(n) / held, 1.0)
				var before := phase
				phase = fmod(phase + lerpf(from, to, progress) / rate, 1.0)
				var value := 0.0
				match wave:
					"square":
						value = 1.0 if phase < duty else -1.0
					"triangle":
						value = 4.0 * absf(phase - 0.5) - 1.0
					"saw":
						value = 2.0 * phase - 1.0
					"sine":
						value = sin(TAU * phase)
					"noise":
						# A new random level once per cycle.
						if n == 0 or phase < before:
							noise = random.randf_range(-1.0, 1.0)
						value = noise
				var gain := volume * (1.0 - fade * progress)
				if n < attack:
					gain *= n / attack
				if n >= held:
					gain *= 1.0 - float(n - held) / tail
				var target := begin + n
				if target >= length:
					if not loop:
						break
					target %= length
				out[target] += value * gain

	# Several tracks at once can pass full scale: bring the loudest to it.
	var peak := 0.0
	for sample in out:
		peak = maxf(peak, absf(sample))
	if peak > 1.0:
		for n in out.size():
			out[n] /= peak
	return out


## The pitch of C4, F#3 or Bb5 in Hz; 0 when it is not a note.
func _hz(note: String) -> float:
	if note.length() < 2 or not NOTES.has(note[0]):
		return 0.0
	var semitone: int = NOTES[note[0]]
	var octave := note.substr(1)
	if octave.begins_with("#"):
		semitone += 1
		octave = octave.substr(1)
	elif octave.begins_with("b"):
		semitone -= 1
		octave = octave.substr(1)
	if not octave.is_valid_int():
		return 0.0
	return 440.0 * pow(2.0, (semitone - 9 + (int(octave) - 4) * 12) / 12.0)


## A 16-bit mono WAV. A loop carries its loop points in a `smpl` chunk, which
## Godot reads when it imports the file.
func _write_wav(path: String, samples: PackedFloat32Array, rate: int, loop: bool) -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for n in samples.size():
		data.encode_s16(n * 2, int(clampf(samples[n], -1.0, 1.0) * 32767.0))
	file.store_buffer("RIFF".to_ascii_buffer())
	file.store_32(36 + data.size() + (68 if loop else 0))
	file.store_buffer("WAVEfmt ".to_ascii_buffer())
	file.store_32(16)
	file.store_16(1)  # PCM
	file.store_16(1)  # mono
	file.store_32(rate)
	file.store_32(rate * 2)
	file.store_16(2)
	file.store_16(16)
	file.store_buffer("data".to_ascii_buffer())
	file.store_32(data.size())
	file.store_buffer(data)
	if loop:
		file.store_buffer("smpl".to_ascii_buffer())
		file.store_32(60)
		# Nine header fields (the third is the sample period in nanoseconds,
		# the eighth says one loop follows), then the loop: first and last
		# sample in its third and fourth fields.
		for value in [0, 0, 1000000000 / rate, 60, 0, 0, 0, 1, 0, 0, 0, 0, samples.size() - 1, 0, 0]:
			file.store_32(value)
	file.close()
	return true
