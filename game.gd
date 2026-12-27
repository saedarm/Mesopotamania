extends Node
## Autoload "Game": the save file, the soldier's look, sounds and shared button styles.

const SAVE := "user://save.json"
const OLD_NAME := "Mission Accomplished"   # what the game used to be called. Its saves still load
const CHAPTER := "Chapter one: Mission Accomplished"
const INK := Color("2b2a22")
const PAPER := Color("f3ead2")
const RED := Color("b23a2a")
const OLIVE := Color("5d6142")

const LEVELS := [
	{"title": "The Museum", "scene": "res://levels/level_museum.tscn", "about": "Something the size of your thumb is missing. It was signed out."},
	{"title": "The Press Hotel", "scene": "res://levels/level_hotel.tscn", "about": "Find the man who signed the form. He only talks in front of waiters."},
	{"title": "The Palace", "scene": "res://levels/level_palace.tscn", "about": "Everything stolen is in one room. So is his golf cart."},
	{"title": "Camp", "scene": "res://levels/level_camp.tscn", "about": "Training. Learn to run, climb, copy clothes and duck."},
]

## Each choice is [name, value, catalog cards needed to unlock it].
const CHOICES := {
	"skin": [["1", "f0c8a4", 0], ["2", "dca77c", 0], ["3", "c08a5e", 0], ["4", "99663f", 0], ["5", "74492c", 0], ["6", "52331f", 0]],
	"hair": [["Buzz cut", "buzz", 0], ["Short", "short", 0], ["Side part", "part", 0], ["Curly", "curly", 0], ["Bun", "bun", 0], ["Bald", "none", 0]],
	"hair_color": [["Black", "2a211d", 0], ["Brown", "5b3a24", 0], ["Blond", "c99a4a", 0], ["Red", "a4502a", 0], ["Gray", "8f8c86", 0], ["Bad dye job", "4f8f8a", 3]],
	"face": [["Nothing", "none", 0], ["Glasses", "glasses", 0], ["Mustache", "mustache", 0], ["Stubble", "stubble", 0], ["Freckles", "freckles", 0], ["Aviators", "aviators", 2]],
	"cap": [["Patrol cap", "cap", 0], ["No hat", "", 0], ["Bandana", "bandana", 0], ["Boonie hat", "boonie", 4], ["Paper hat", "paper", 6]],
	"helmet": [["Standard", "helmet", 0], ["Goggles", "goggles", 0], ["Card in the band", "card", 5], ["Gold helmet", "gold", 9]],
	"uniform": [["Desert tan", "b8a878", 0], ["Olive", "7a7d55", 0], ["Gray", "8e938f", 0], ["Wrong shipment", "4d6f8f", 7]],
}

const CAMP := 3              # the training level. The first three are the story
const VERSION := 3           # raise this when half-finished levels from an old version would break

var level := 0
var done := [false, false, false, false]
var story := {}              # what people remember: "karim_hurt", "favor_faris" and so on
var cards: Array = []                # ids such as "0-2": level, card
var look := {"name": "Pruitt", "skin": 1, "hair": 1, "hair_color": 1, "face": 0, "cap": 0, "helmet": 0, "uniform": 0}
var volume := 0.7
var music_volume := 0.5
var progress := {}                   # half-finished levels: "0" -> what the level saved
var easy := false
var menu_page := "title"             # which menu page to open when we return to it
var theme := Theme.new()
var stencil: Font = load("res://assets/stencil.ttf")
var _sounds := {}
var _players: Array[AudioStreamPlayer] = []
var _music := AudioStreamPlayer.new()
var _song := ""


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	_load()
	add_child(_music)
	_make_theme()
	_make_sounds()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and get_tree().current_scene is Level:
		get_tree().current_scene.toggle_pause()


func choice(part: String):
	return CHOICES[part][look[part]][1]


func start_level(index: int) -> void:
	level = index
	get_tree().paused = false
	get_tree().change_scene_to_file(LEVELS[index].scene)


## Songs are the music_*.ogg files.
func music(song: String) -> void:
	if song != _song:
		_song = song
		var stream: AudioStreamOggVorbis = load("res://assets/music_%s.ogg" % song)
		stream.loop = true
		_music.stream = stream
		_music.play()
	_music.volume_db = linear_to_db(maxf(music_volume, 0.0001)) - 9


func restart_level() -> void:
	progress.erase(str(level))
	start_level(level)


func open_menu(page := "title") -> void:
	menu_page = page
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")


func is_open(index: int) -> bool:
	return index == 0 or index == CAMP or done[index - 1]


## The first story level that isn't finished, or -1.
func next_level() -> int:
	for i in CAMP:
		if not done[i]: return i
	return -1


## Names of the clothes unlocked since the player had this many cards.
func unlocked_since(before: int) -> Array:
	var names := []
	for part in CHOICES:
		for option in CHOICES[part]:
			if option[2] > before and option[2] <= cards.size():
				names.append(option[0])
	return names


func favors() -> int:
	return story.keys().filter(func(k): return k.begins_with("favor_")).size()


func cards_in(index: int) -> int:
	return cards.filter(func(id): return id.begins_with("%d-" % index)).size()


# --- Save file ---------------------------------------------------------------

func save() -> void:
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version": VERSION, "story": story, "done": done, "cards": cards, "look": look, "volume": volume, "music": music_volume, "progress": progress, "easy": easy}))


func _load() -> void:
	if not FileAccess.file_exists(SAVE):
		var old := OS.get_user_data_dir().get_base_dir().path_join(OLD_NAME + "/save.json")
		if not FileAccess.file_exists(old):
			return
		DirAccess.copy_absolute(old, SAVE)
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if not data is Dictionary:
		return
	for i in done.size():
		done[i] = i < data.get("done", []).size() and bool(data.done[i])
	cards = data.get("cards", [])
	volume = data.get("volume", volume)
	music_volume = data.get("music", music_volume)
	story = data.get("story", {})
	if data.get("version", 0) == VERSION:
		progress = data.get("progress", {})
	easy = data.get("easy", easy)
	for part in look:
		if part == "name":
			look.name = str(data.get("look", {}).get("name", look.name))
		else:
			look[part] = clampi(int(data.get("look", {}).get(part, 0)), 0, CHOICES[part].size() - 1)


func erase() -> void:
	done = [false, false, false, false]
	story = {}
	cards = []
	progress = {}
	for part in CHOICES:
		if CHOICES[part][look[part]][2] > 0:
			look[part] = 0
	save()


# --- Styles ------------------------------------------------------------------

func box(color: Color, radius := 4, border := 0, border_color := INK, margin := 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border)
	style.border_color = border_color
	style.set_content_margin_all(margin)
	return style


func _make_theme() -> void:
	theme.default_font_size = 20
	theme.set_color("font_color", "Label", INK)
	theme.set_font("font", "Button", stencil)
	theme.set_font_size("font_size", "Button", 24)
	theme.set_stylebox("normal", "Button", box(OLIVE))
	theme.set_stylebox("hover", "Button", box(OLIVE.lightened(0.14)))
	theme.set_stylebox("pressed", "Button", box(RED))
	theme.set_stylebox("disabled", "Button", box(Color("b9b196")))
	theme.set_stylebox("focus", "Button", box(Color(0, 0, 0, 0), 4, 3, INK))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		theme.set_color(state, "Button", PAPER)
	theme.set_color("font_disabled_color", "Button", Color("7d7762"))
	theme.set_stylebox("panel", "PanelContainer", box(PAPER, 4, 0, INK, 16))
	theme.set_stylebox("normal", "LineEdit", box(Color("fffaf0"), 4, 2))
	theme.set_stylebox("focus", "LineEdit", box(Color(0, 0, 0, 0), 4, 3, RED))
	theme.set_color("font_color", "LineEdit", INK)
	theme.set_color("caret_color", "LineEdit", INK)


func text(words: String, size := 20, heading := false, color := INK) -> Label:
	var label := Label.new()
	label.text = words
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if heading:
		label.add_theme_font_override("font", stencil)
	return label


func button(words: String, action: Callable, width := 0.0) -> Button:
	var b := Button.new()
	b.text = words
	b.custom_minimum_size = Vector2(width, 48)
	b.pressed.connect(func():
		play("click")
		action.call())
	return b


## Volume and fight difficulty. Used by the main menu and the pause menu.
func options_rows() -> VBoxContainer:
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 12)
	var volume_button := Button.new()
	var music_button := Button.new()
	var fight_button := Button.new()
	var label := func():
		volume_button.text = "Sound: %d%%" % roundi(volume * 100)
		music_button.text = "Music: %d%%" % roundi(music_volume * 100)
		fight_button.text = "Fights: 5 hits" if easy else "Fights: 3 hits"
	volume_button.pressed.connect(func():
		volume = fmod(volume + 0.1, 1.05)
		if volume < 0.05: volume = 0.0
		label.call()
		play("click")
		save())
	music_button.pressed.connect(func():
		music_volume = fmod(music_volume + 0.1, 1.05)
		if music_volume < 0.05: music_volume = 0.0
		label.call()
		music(_song)
		save())
	fight_button.pressed.connect(func():
		easy = not easy
		label.call()
		play("click")
		save())
	for b in [volume_button, music_button, fight_button]:
		b.custom_minimum_size = Vector2(320, 48)
		rows.add_child(b)
	label.call()
	return rows


# --- Sounds, made from math so there are no audio files ----------------------

func play(sound: String) -> void:
	if volume <= 0 or not _sounds.has(sound):
		return
	for p in _players:
		if not p.playing:
			p.stream = _sounds[sound]
			p.volume_db = linear_to_db(volume) - 6
			p.play()
			return


func _make_sounds() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	# name: [seconds, start pitch, end pitch, how much noise from 0 to 1]
	var recipes := {
		"click": [0.05, 700, 500, 0.0], "talk": [0.07, 260, 210, 0.0], "jump": [0.13, 240, 460, 0.0],
		"shot": [0.16, 190, 50, 0.85], "enemy_shot": [0.2, 120, 40, 0.85], "hit": [0.14, 170, 60, 0.4],
		"pickup": [0.22, 520, 1040, 0.0], "lose": [0.5, 300, 80, 0.1], "bounce": [0.25, 140, 520, 0.0],
		"stamp": [0.18, 90, 45, 0.5], "cart": [0.7, 60, 130, 0.35], "win": [0.5, 392, 784, 0.0],
		"door": [0.16, 110, 70, 0.3], "splash": [0.3, 300, 90, 0.8], "flap": [0.18, 300, 200, 0.7], "meow": [0.35, 620, 430, 0.0], "zip": [0.6, 300, 900, 0.3], "step": [0.04, 120, 80, 0.7], "alert": [0.3, 500, 900, 0.1], "crash": [0.4, 160, 40, 0.8],
	}
	for key in recipes:
		var r: Array = recipes[key]
		var count := int(r[0] * 22050)
		var data := PackedByteArray()
		data.resize(count * 2)
		var phase := 0.0
		for i in count:
			var t := float(i) / count
			phase += lerpf(r[1], r[2], t) / 22050.0
			var tone := signf(sin(phase * TAU)) * 0.35 + sin(phase * TAU) * 0.4
			var sample := lerpf(tone, randf_range(-1, 1), r[3]) * pow(1.0 - t, 1.6)
			data.encode_s16(i * 2, int(sample * 15000))
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = 22050
		wav.data = data
		_sounds[key] = wav
