# UT Millennium start window.
# 1. Shows the picture of UT's Tutorial map (exported once from the player's
#    own game files into "UT Millennium Data\Game\Splash" by the launcher;
#    the ladder artwork if that's missing), the title and a short line.
#    No game art is shipped.
# 2. First start only: removes Windows' "downloaded from the internet" mark
#    from our folder (so nobody has to tick "Unblock" on the zip) and hides
#    "UT Millennium.pck" (Godot only finds it next to this program).
# 3. Set up already: starts the launcher without a window and stays up as the
#    loading screen until UT Millennium's menu is up.
#    Not set up yet: opens the launcher's setup window and closes.
extends Control

const DATA := "UT Millennium Data"
const CMD := "UT Millennium Data/UT Millennium Launcher.cmd"
const MENU_LINE := "UTM EnterLevel mode=0"   # the game writes this when the menu is up
const MAX_WAIT := 120.0                      # seconds; the game keeps loading anyway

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

const GOLD := Color(1.0, 0.78, 0.15)
const LINES := [
	"Welcome to the Tournament, Contender.",
	"Welcome, Contender. Try not to die.",
	"The arena is ready. Are you?",
	"Contender, your match awaits.",
	"Fight well. The crowd is watching.",
	"Frag first. Ask questions later.",
	"Win the crowd. Win the Tournament.",
	"Liandri thanks you for your sacrifice.",
]

func _build_window() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.02)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var art := _map_picture()
	if art == null:
		art = _ladder_art(_splash_tiles())
	if art:
		# soft, dark backdrop from the same picture
		var back := TextureRect.new()
		back.texture = art
		back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		back.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		back.set_anchors_preset(Control.PRESET_FULL_RECT)
		back.modulate = Color(0.2, 0.22, 0.2)
		add_child(back)
		# the picture itself, framed, on the left
		var frame := ColorRect.new()
		frame.color = GOLD
		frame.position = Vector2(56, 86)
		frame.size = Vector2(372, 372)
		add_child(frame)
		var pic := TextureRect.new()
		pic.texture = art
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.position = Vector2(59, 89)
		pic.size = Vector2(366, 366)
		pic.clip_contents = true
		add_child(pic)
	var x := 470.0 if art else 0.0
	var w := 450.0 if art else 960.0
	var align := HORIZONTAL_ALIGNMENT_LEFT if art else HORIZONTAL_ALIGNMENT_CENTER
	var punchy := SystemFont.new()   # Windows' own Impact if it's there, else the default font
	punchy.font_names = PackedStringArray(["Impact", "Arial Black", "Sans-Serif"])
	var title := Label.new()
	title.text = "UT MILLENNIUM"
	title.add_theme_font_override("font", punchy)
	var tsize := 64
	while tsize > 28 and punchy.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, tsize).x > w - 24:
		tsize -= 2   # fit the title whatever font Windows gives us
	title.add_theme_font_size_override("font_size", tsize)
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_color_override("font_outline_color", Color.BLACK)
	title.add_theme_constant_override("outline_size", 10)
	title.position = Vector2(x, 150)
	title.size = Vector2(w, 90)
	title.horizontal_alignment = align
	add_child(title)
	var bar := ColorRect.new()   # thin gold line under the title
	bar.color = GOLD
	bar.size = Vector2(120, 4)
	bar.position = Vector2(x + 4 if art else 420.0, 244)
	add_child(bar)
	var line := Label.new()
	line.text = LINES[randi() % LINES.size()]
	line.add_theme_font_size_override("font_size", 26)
	line.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95))
	line.add_theme_color_override("font_outline_color", Color.BLACK)
	line.add_theme_constant_override("outline_size", 6)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.position = Vector2(x + 2, 262)
	line.size = Vector2(w - 20, 80)
	line.horizontal_alignment = align
	add_child(line)
	status = Label.new()
	status.text = "Starting..."
	status.add_theme_font_size_override("font_size", 18)
	status.add_theme_color_override("font_color", GOLD)
	status.position = Vector2(x + 2, 410)
	status.size = Vector2(w - 20, 30)
	status.horizontal_alignment = align
	add_child(status)

# The Tutorial map's own picture (the one the game shows for the map),
# exported once from the player's files by the launcher.
func _map_picture() -> Texture2D:
	var f := game_dir.path_join("Splash/map.png")
	if not FileAccess.file_exists(f):
		return null
	var img := Image.load_from_file(f)
	return ImageTexture.create_from_image(img) if img else null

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
			status.text = "Windows didn't let UT Millennium start."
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
		status.text = "Windows didn't let UT Millennium start."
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
# .pck so the folder shows only "UT Millennium", the README and the Data folder.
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
