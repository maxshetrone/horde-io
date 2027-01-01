extends Node
## Desktop self-updater (autoload "Updater").
## Asks the GitHub Releases API for the latest version; if newer than D.VERSION, the title screen shows an
## UPDATE button. Installing downloads the release zip, verifies its sha256, extracts the new exe + pck and
## writes a tiny helper script that waits for this process to exit, swaps the files and relaunches the game.
## Saves (user:// -> %APPDATA%) and the mods/ folder are never touched. Web builds update themselves and
## are skipped here.

const D = preload("res://scripts/data.gd")
const API_URL := "https://api.github.com/repos/maxshetrone/horde-io/releases/latest"

var available: Dictionary = {}
var last_manual := false
var state := "idle"
var _http: HTTPRequest = null

signal checked(has_update)

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    if not Save.selftest:
        _cleanup_old()

func _cleanup_old() -> void:
    for p in ["user://update/update.zip", "user://update/stage/HordeIO.exe", "user://update/stage/HordeIO.x86_64", "user://update/stage/HordeIO.pck"]:
        if FileAccess.file_exists(p):
            DirAccess.remove_absolute(ProjectSettings.globalize_path(p))

## True only in an exported desktop build (not web, not the editor, not selftests).
func can_self_update() -> bool:
    if Save.selftest or OS.has_feature("web") or OS.has_feature("editor") or OS.has_feature("mobile"):
        return false
    return OS.get_name() == "Windows" or OS.get_name() == "Linux"

func check_async(manual: bool = false) -> void:
    last_manual = manual
    if Save.selftest or OS.has_feature("web") or state != "idle":
        if manual:
            checked.emit(false)
        return
    state = "checking"
    _http = HTTPRequest.new()
    _http.timeout = 30.0
    _http.max_redirects = 10
    add_child(_http)
    _http.request_completed.connect(_on_check_done)
    var err := _http.request(API_URL, ["Accept: application/vnd.github+json", "User-Agent: HordeIO-updater"])
    if err != OK:
        _free_http()
        state = "idle"
        checked.emit(false)

func _free_http() -> void:
    if _http != null:
        _http.queue_free()
        _http = null

func _on_check_done(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
    _free_http()
    state = "idle"
    if result != HTTPRequest.RESULT_SUCCESS or code != 200:
        checked.emit(false)
        return
    var parsed = JSON.parse_string(body.get_string_from_utf8())
    if typeof(parsed) != TYPE_DICTIONARY:
        checked.emit(false)
        return
    available = parse_release(parsed, D.VERSION, OS.get_name())
    checked.emit(not available.is_empty())

## Downloads the release zip, verifies + extracts it and launches the swap helper. on_status(msg) reports
## progress (toasts). The app quits when the helper is launched.
func begin_install(on_status: Callable) -> void:
    if available.is_empty() or state != "idle":
        return
    if not can_self_update():
        on_status.call("Self-update only works in the downloaded desktop build.")
        return
    state = "downloading"
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://update"))
    _http = HTTPRequest.new()
    _http.timeout = 180.0
    _http.max_redirects = 10
    _http.download_file = "user://update/update.zip"
    add_child(_http)
    _http.request_completed.connect(_on_download_done.bind(on_status))
    var err := _http.request(str(available["url"]), ["User-Agent: HordeIO-updater"])
    if err != OK:
        _free_http()
        state = "idle"
        on_status.call("Update download could not start (check your connection).")

func _on_download_done(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray, on_status: Callable) -> void:
    _free_http()
    if result != HTTPRequest.RESULT_SUCCESS or code != 200:
        state = "idle"
        on_status.call("Update download failed (HTTP %d)." % code)
        return
    var digest := str(available.get("digest", ""))
    if digest != "" and FileAccess.get_sha256("user://update/update.zip") != digest.trim_prefix("sha256:"):
        state = "idle"
        on_status.call("Update download was corrupted - try again.")
        return
    var staged := staged_exe_name()
    if not extract_stage("user://update/update.zip", "user://update/stage", staged):
        state = "idle"
        on_status.call("Update zip was unexpected - download it from the releases page.")
        return
    var exe_path := OS.get_executable_path()
    var game_dir := exe_path.get_base_dir()
    var stage_dir := ProjectSettings.globalize_path("user://update/stage")
    var script_text := ""
    var script_path := ""
    if OS.get_name() == "Windows":
        script_text = win_script(exe_path, stage_dir, staged)
        script_path = game_dir.path_join("HordeIO_update.bat")
    else:
        script_text = lin_script(exe_path, stage_dir, staged)
        script_path = game_dir.path_join("HordeIO_update.sh")
    var fo := FileAccess.open(script_path, FileAccess.WRITE)
    if fo == null:
        state = "idle"
        on_status.call("Game folder is read-only - grab the update from the releases page.")
        return
    fo.store_string(script_text)
    fo.close()
    if OS.get_name() == "Windows":
        OS.create_process("cmd.exe", ["/c", script_path])
    else:
        OS.create_process("sh", [script_path])
    state = "idle"
    on_status.call("Updating to v%s - restarting..." % str(available.get("version", "")))
    Save.save_now()
    get_tree().quit()

# ---------------------------------------------------------------- pure helpers (covered by the selftest)

static func ver_tuple(v: String) -> Array:
    var s := v.strip_edges().trim_prefix("v").trim_prefix("V")
    var parts := s.split(".")
    var out := [0, 0, 0]
    for i in mini(3, parts.size()):
        out[i] = int(parts[i])
    return out

static func ver_gt(a: String, b: String) -> bool:
    var ta := ver_tuple(a)
    var tb := ver_tuple(b)
    for i in 3:
        if int(ta[i]) != int(tb[i]):
            return int(ta[i]) > int(tb[i])
    return false

static func asset_for(assets: Array, os_name: String) -> String:
    var suffix := ""
    if os_name == "Windows":
        suffix = "-windows.zip"
    elif os_name == "Linux":
        suffix = "-linux.zip"
    else:
        return ""
    for a in assets:
        if typeof(a) == TYPE_DICTIONARY and str(a.get("name", "")).ends_with(suffix):
            return str(a.get("browser_download_url", ""))
    return ""

static func parse_release(rel: Dictionary, cur_version: String, os_name: String) -> Dictionary:
    var tag := str(rel.get("tag_name", ""))
    if tag == "" or not ver_gt(tag, cur_version):
        return {}
    var assets: Array = rel.get("assets", [])
    var url := asset_for(assets, os_name)
    if url == "":
        return {}
    var digest := ""
    for a in assets:
        if typeof(a) == TYPE_DICTIONARY and str(a.get("browser_download_url", "")) == url:
            digest = str(a.get("digest", ""))
    return {"version": tag.trim_prefix("v").trim_prefix("V"), "url": url, "digest": digest}

static func staged_exe_name() -> String:
    return "HordeIO.exe" if OS.get_name() == "Windows" else "HordeIO.x86_64"

## Extracts the exe + pck from a release zip into stage_dir. Other entries (mods/, ...) are ignored.
static func extract_stage(zip_path: String, stage_dir: String, exe_name: String) -> bool:
    var zr := ZIPReader.new()
    if zr.open(zip_path) != OK:
        return false
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(stage_dir))
    var want := [exe_name, "HordeIO.pck"]
    var got := 0
    for f in zr.get_files():
        var base := str(f).get_file()
        if want.has(base):
            var data: PackedByteArray = zr.read_file(f)
            var fo := FileAccess.open(stage_dir.path_join(base), FileAccess.WRITE)
            if fo == null:
                zr.close()
                return false
            fo.store_buffer(data)
            fo.close()
            got += 1
    zr.close()
    return got >= want.size()

static func win_script(exe_path: String, stage_dir: String, staged_exe: String) -> String:
    var dst := exe_path.replace("/", "\\")
    var src := stage_dir.path_join(staged_exe).replace("/", "\\")
    var srcp := stage_dir.path_join("HordeIO.pck").replace("/", "\\")
    var exe_name := exe_path.get_file()
    var lines := [
        "@echo off",
        "title Horde!.io updater",
        ":wait",
        "tasklist /FI \"IMAGENAME eq " + exe_name + "\" 2>nul | find /I \"" + exe_name + "\" >nul",
        "if not errorlevel 1 (",
        "  ping -n 2 127.0.0.1 >nul",
        "  goto wait",
        ")",
        "copy /Y \"" + src + "\" \"" + dst + "\" >nul",
        "copy /Y \"" + srcp + "\" \"" + dst.get_base_dir() + "\\HordeIO.pck\" >nul",
        "start \"\" \"" + dst + "\"",
        "(goto) 2>nul & del \"%~f0\"",
    ]
    return "\r\n".join(lines) + "\r\n"

static func lin_script(exe_path: String, stage_dir: String, staged_exe: String) -> String:
    var exe_name := exe_path.get_file()
    var lines := [
        "#!/bin/sh",
        "while pgrep -x \"" + exe_name + "\" >/dev/null 2>&1; do sleep 0.5; done",
        "cp -f \"" + stage_dir.path_join(staged_exe) + "\" \"" + exe_path + "\"",
        "cp -f \"" + stage_dir.path_join("HordeIO.pck") + "\" \"" + exe_path.get_base_dir().path_join("HordeIO.pck") + "\"",
        "chmod +x \"" + exe_path + "\"",
        "rm -f \"$0\"",
        "cd \"" + exe_path.get_base_dir() + "\" && ./" + exe_name + " >/dev/null 2>&1 &",
    ]
    return "\n".join(lines) + "\n"
