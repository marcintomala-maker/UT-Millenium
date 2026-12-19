# UT Millenium start window.
# 1. Shows Unreal Tournament's own ladder artwork and logo (exported once from
#    the player's own game files into "UT Millenium Data\Game\Splash" by the
#    launcher) and a random map description or team bio from the player's own
#    Botpack.int. No game art or text is shipped.
# 2. First start only: removes Windows' "downloaded from the internet" mark
#    from our folder (so nobody has to tick "Unblock" on the zip) and hides
#    "UT Millenium.pck" (Godot only finds it next to this program).
# 3. Set up already: starts the launcher without a window and stays up as the
#    loading screen until UT Millenium's menu is up.
#    Not set up yet: opens the launcher's setup window and closes.
extends Control

const DATA := "UT Millenium Data"
const CMD := "UT Millenium Data/UT Millenium Launcher.cmd"
const MENU_LINE := "UTM EnterLevel mode=0"   # the game writes this when the menu is up
const MAX_WAIT := 120.0                      # seconds; the game keeps loading anyway
const UT_GUESSES := [
	"C:/Program Files (x86)/Steam/steamapps/common/Unreal Tournament",
	"C:/Program Files/Steam/steamapps/common/Unreal Tournament",
	"C:/Steam/steamapps/common/Unreal Tournament",
	"D:/Steam/steamapps/common/Unreal Tournament",
	"D:/SteamLibrary/steamapps/common/Unreal Tournament",
	"C:/GOG Games/Unreal Tournament GOTY",
	"C:/Program Files (x86)/GOG Galaxy/Games/Unreal Tournament GOTY",
	"C:/UnrealTournament",
]

var base_dir := ""
var game_dir := ""
var status: Label
var loading := false
var dots := 0.0

func _ready() -> void:
	base_dir = OS.get_executable_path().get_base_dir()
	if OS.has_feature("editor") and not FileAccess.file_exists(base_dir.path_join(CMD)):
		base_dir = ProjectSettings.globalize_path("res://")   # running from the editor while testing
	var test_dir := OS.get_environment("UTM_TEST_BASE")      # Linux test harness only
	if test_dir != "":
		base_dir = test_dir
	game_dir = base_dir.path_join(DATA).path_join("Game")
	_set_icon()
	_build_window()
	await get_tree().process_frame
	await get_tree().process_frame   # let the window draw before the slow parts
	_run()

func _process(delta: float) -> void:
	if loading:
		dots += delta * 3.0
		status.text = "LOADING" + ".".repeat(int(dots) % 4)

func _unhandled_input(event: InputEvent) -> void:
	# Esc or a click hides this window; the game keeps loading
	if loading and ((event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE) or (event is InputEventMouseButton and event.pressed)):
		get_tree().quit()

# ---------------------------------------------------------------------------
# The window

func _build_window() -> void:
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var tiles := _splash_tiles()
	var ladder := _ladder_art(tiles)
	if ladder:
		var pic := TextureRect.new()
		pic.texture = ladder
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.set_anchors_preset(Control.PRESET_FULL_RECT)
		add_child(pic)
	var shade := ColorRect.new()   # darker band at the bottom so the text reads well
	shade.color = Color(0, 0, 0, 0.72)
	shade.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	shade.offset_top = -200
	add_child(shade)

	var logo_ok := true
	for i in 3:
		if not tiles.has("utlogo%d" % (i + 1)):
			logo_ok = false
	var title_y := 30.0
	if logo_ok:
		var size := 112.0
		var x0 := (960.0 - size * 3.0) / 2.0
		for i in 3:
			var t := TextureRect.new()
			t.texture = tiles["utlogo%d" % (i + 1)]
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_SCALE
			t.position = Vector2(x0 + size * i, 24)
			t.size = Vector2(size, size)
			add_child(t)
		title_y = 24 + size
	var title := Label.new()
	title.text = "MILLENIUM" if logo_ok else "UT MILLENIUM"
	title.add_theme_font_size_override("font_size", 44 if logo_ok else 60)
	title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.2))
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(0, title_y)
	title.size = Vector2(960, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var flavor := _flavor()
	var head := Label.new()
	head.text = flavor[0]
	head.add_theme_font_size_override("font_size", 22)
	head.add_theme_color_override("font_color", Color(1.0, 0.82, 0.2))
	head.position = Vector2(60, 540 - 186)
	head.size = Vector2(840, 30)
	add_child(head)
	var body := Label.new()
	body.text = flavor[1]
	body.add_theme_font_size_override("font_size", 17)
	body.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.max_lines_visible = 5
	body.position = Vector2(60, 540 - 152)
	body.size = Vector2(840, 110)
	add_child(body)
	status = Label.new()
	status.text = "Starting..."
	status.add_theme_font_size_override("font_size", 20)
	status.add_theme_color_override("font_color", Color(1.0, 0.82, 0.2))
	status.position = Vector2(60, 540 - 38)
	status.size = Vector2(840, 30)
	add_child(status)

# Textures the launcher exported from the player's own UT files with the
# OldUnreal ucc tool (names like "Skins.Ladr11.png" or "UTLogo1.png").
# Returns lower-case texture name -> Texture2D.
func _splash_tiles() -> Dictionary:
	var out := {}
	var dir := game_dir.path_join("Splash")
	var d := DirAccess.open(dir)
	if d == null:
		return out
	for f in d.get_files():
		if f.get_extension().to_lower() != "png":
			continue
		var name := f.get_basename().get_extension()   # "Skins.Ladr11" -> "Ladr11"
		if name == "":
			name = f.get_basename()
		name = name.to_lower()
		if not (name.begins_with("ladr") or name.begins_with("utlogo")):
			continue
		var img := Image.load_from_file(dir.path_join(f))
		if img:
			out[name] = ImageTexture.create_from_image(img)
	return out

# The Tournament ladder artwork: 4 x 3 tiles (Ladr11 .. Ladr34), as in the game.
func _ladder_art(tiles: Dictionary) -> Texture2D:
	var first: Texture2D = tiles.get("ladr11")
	if first == null:
		return null
	var tw := first.get_width()
	var th := first.get_height()
	var art := Image.create(tw * 4, th * 3, false, Image.FORMAT_RGBA8)
	for r in 3:
		for c in 4:
			var t: Texture2D = tiles.get("ladr%d%d" % [r + 1, c + 1])
			if t == null:
				return null
			var img := t.get_image()
			img.convert(Image.FORMAT_RGBA8)
			if img.get_width() != tw or img.get_height() != th:
				img.resize(tw, th)
			art.blit_rect(img, Rect2i(0, 0, tw, th), Vector2i(c * tw, r * th))
	return ImageTexture.create_from_image(art)

# A random map description or team bio from UT's own Botpack.int:
# [heading, text]. Falls back to a plain line.
func _flavor() -> Array:
	var items := []
	for f in _botpack_places():
		if FileAccess.file_exists(f):
			items = _read_flavor(f)
			if items.size() > 0:
				break
	if items.is_empty():
		return ["Quick Play for Unreal Tournament (1999)", "Pick EASY, MEDIUM or HARD and you're in a match."]
	return items[randi() % items.size()]

func _botpack_places() -> Array:
	var places := [game_dir.path_join("System/Botpack.int")]
	var saved := game_dir.path_join("utpath.txt")
	if FileAccess.file_exists(saved):
		var ut := FileAccess.get_file_as_string(saved).strip_edges().replace("\\", "/")
		if ut != "":
			places.append(ut.path_join("System/Botpack.int"))
	for g in UT_GUESSES:
		places.append(g.path_join("System/Botpack.int"))
	return places

func _read_flavor(path: String) -> Array:
	var raw := FileAccess.get_file_as_bytes(path)
	var text := ""
	if raw.size() >= 2 and raw[0] == 0xFF and raw[1] == 0xFE:
		text = raw.slice(2).get_string_from_utf16()
	else:
		if raw.size() >= 3 and raw[0] == 0xEF and raw[1] == 0xBB and raw[2] == 0xBF:
			raw = raw.slice(3)
		text = raw.get_string_from_utf8()
		if text == "":   # old Windows text (not UTF-8): keep the plain letters
			var ascii := PackedByteArray()
			for b in raw:
				ascii.append(b if b < 128 else 32)
			text = ascii.get_string_from_ascii()
	var out := []
	var titles := {}
	var descs := {}
	var team := ""
	for line in text.split("\n"):
		line = line.strip_edges()
		if line.begins_with("["):
			for k in descs:
				if titles.has(k):
					out.append(["Tournament map: " + titles[k], descs[k]])
			titles = {}
			descs = {}
			team = ""
			continue
		var eq := line.find("=")
		if eq < 0:
			continue
		var key := line.substr(0, eq)
		var val := line.substr(eq + 1).strip_edges().trim_prefix("\"").trim_suffix("\"")
		if val == "":
			continue
		if key.begins_with("MapTitle["):
			titles[key.substr(9)] = val
		elif key.begins_with("MapDescription["):
			descs[key.substr(15)] = val
		elif key == "TeamName":
			team = val
		elif key == "TeamBio" and team != "":
			out.append(["Team: " + team, val])
	for k in descs:
		if titles.has(k):
			out.append(["Tournament map: " + titles[k], descs[k]])
	# long texts don't fit the window
	return out.filter(func(i): return i[1].length() <= 380)

# Window and taskbar icon: Unreal Tournament's own icon, taken from the
# player's private game copy and saved as a picture once. Needs PowerShell's
# full language mode; without it there's simply no icon.
func _set_icon() -> void:
	var exe := game_dir.path_join("System/UnrealTournament.exe")
	var png := game_dir.path_join("utm_icon.png")
	if OS.get_name() == "Windows" and not FileAccess.file_exists(png) and FileAccess.file_exists(exe):
		var ps := "Add-Type -AssemblyName System.Drawing; $i = [System.Drawing.Icon]::ExtractAssociatedIcon('%s'); $b = $i.ToBitmap(); $b.Save('%s', [System.Drawing.Imaging.ImageFormat]::Png)" % [_win(exe), _win(png)]
		_powershell(ps)
	if FileAccess.file_exists(png):
		var img := Image.load_from_file(png)
		if img:
			DisplayServer.set_icon(img)

# ---------------------------------------------------------------------------
# Starting

func _run() -> void:
	var cmd := base_dir.path_join(CMD)
	if not FileAccess.file_exists(cmd):
		status.text = "Can't find \"%s\". Please unzip the whole download again." % CMD.get_file()
		await get_tree().create_timer(6.0).timeout
		get_tree().quit(1)
		return
	var data_dir := base_dir.path_join(DATA)
	var marker := data_dir.path_join("unblocked.ok")
	if not FileAccess.file_exists(marker):
		status.text = "Getting ready (first start)..."
		await get_tree().process_frame
		_unblock(base_dir, OS.get_executable_path().get_basename() + ".pck")
		var f := FileAccess.open(marker, FileAccess.WRITE)
		if f:
			f.store_line("1")
			f.close()
	# read by the launcher: the Desktop shortcut opens this window, not the .cmd
	OS.set_environment("UTM_ENTRY", OS.get_executable_path())
	var ready_to_play := FileAccess.file_exists(game_dir.path_join("setup.ok")) and FileAccess.file_exists(game_dir.path_join("System/UnrealTournament.exe"))
	if not ready_to_play:
		# first time setup asks questions in the launcher's own window
		status.text = "First time setup: a window opens to find Unreal Tournament."
		var spid := _start_cmd(cmd, true)
		if spid <= 0:
			status.text = "Windows didn't let UT Millenium start."
		await get_tree().create_timer(2.5 if spid > 0 else 8.0).timeout
		get_tree().quit()
		return
	# set up: this window is the loading screen
	var log_file := game_dir.path_join("System/UnrealTournament.log")
	var problem := data_dir.path_join("last_problem.txt")
	var handed := data_dir.path_join("window.close")
	for f in [log_file, problem, handed]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	OS.set_environment("UTM_FROMWINDOW", "1")
	var pid := _start_cmd(cmd, false)
	if pid <= 0:
		status.text = "Windows didn't let UT Millenium start."
		await get_tree().create_timer(8.0).timeout
		get_tree().quit(1)
		return
	loading = true
	var waited := 0.0
	while waited < MAX_WAIT:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25
		if FileAccess.file_exists(problem) or FileAccess.file_exists(handed):
			break
		if FileAccess.file_exists(log_file) and FileAccess.get_file_as_string(log_file).contains(MENU_LINE):
			break
	get_tree().quit()

func _start_cmd(cmd: String, console: bool) -> int:
	if OS.get_name() != "Windows":   # Linux test harness: run a stand-in script
		return OS.create_process("/bin/sh", [cmd.get_basename() + ".sh"], false)
	return OS.create_process("cmd.exe", ["/c", cmd.replace("/", "\\")], console)

# Removes the "downloaded from the internet" mark from every file in our folder
# (Windows' own Unblock-File, run by Windows' own PowerShell), and hides our
# .pck so the folder shows only "UT Millenium", the README and the Data folder.
func _unblock(dir: String, pck: String) -> void:
	if OS.get_name() != "Windows":
		return
	_powershell("Get-ChildItem -LiteralPath '%s' -Recurse -File | Unblock-File -ErrorAction SilentlyContinue; try { $p = Get-Item -LiteralPath '%s' -Force -ErrorAction Stop; $p.Attributes = $p.Attributes -bor [IO.FileAttributes]::Hidden } catch { }" % [_win(dir), _win(pck)])

func _powershell(ps: String) -> void:
	var enc := Marshalls.raw_to_base64(ps.to_utf16_buffer())
	OS.execute("powershell.exe", ["-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-EncodedCommand", enc])

# a path inside a '...' PowerShell string
func _win(p: String) -> String:
	return p.replace("/", "\\").replace("'", "''")
