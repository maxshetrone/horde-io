extends Node
## Discord Rich Presence (Windows desktop). A tiny pure-GDScript Discord IPC client: it talks to the
## local Discord app over its named pipe (\\?\pipe\discord-ipc-N) with FileAccess - no plugins needed.
## Set APP_ID to your Discord application id (discord.com/developers/applications -> New Application ->
## copy "Application ID") to switch it on. When APP_ID is empty, Discord isn't running, or on web /
## Linux / selftests, everything stays a no-op.

const D = preload("res://scripts/data.gd")
const APP_ID := "1588718676519948379"
const PIPE_FMT := "\\\\?\\pipe\\discord-ipc-%d"
const OP_HANDSHAKE := 0
const OP_FRAME := 1
const OP_CLOSE := 2
const OP_PING := 3
const OP_PONG := 4
const THROTTLE := 4.0

var connected := false
var _f: FileAccess = null
var _details := ""
var _state := ""
var _want := {}
var _want_dirty := false
var _start_unix := 0
var _last_send := -1000.0
var _nonce := 0
var _run_mode := false
var _run_hero := ""

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    if Save.selftest or OS.has_feature("web") or OS.get_name() != "Windows" or APP_ID == "":
        return
    _connect()

func _connect() -> void:
    for i in 10:
        var f := FileAccess.open(PIPE_FMT % i, FileAccess.READ_WRITE)
        if f != null:
            _f = f
            break
    if _f == null:
        return
    _write(OP_HANDSHAKE, '{"v":1,"client_id":"%s"}' % APP_ID)
    for k in 8:
        var fr := _read()
        if fr.is_empty():
            break
        var op := int(fr["op"])
        if op == OP_CLOSE:
            break
        if op == OP_FRAME and str(fr["text"]).contains("\"READY\""):
            connected = true
            break
    if not connected:
        _f.close()
        _f = null

func _write(op: int, text: String) -> void:
    if _f == null:
        return
    _f.store_buffer(make_frame(op, text))
    _f.flush()

## Blocking read of one frame -> {"op": int, "text": String}, or {} on close/failure.
func _read() -> Dictionary:
    if _f == null:
        return {}
    var hdr := _f.get_buffer(8)
    var hd := parse_header(hdr)
    if hd.is_empty():
        return {}
    var ln := int(hd[1])
    var body := _f.get_buffer(ln)
    if body.size() < ln:
        return {}
    return {"op": int(hd[0]), "text": body.get_string_from_utf8()}

## Read the reply to our command; answer PINGs and bail out on CLOSE.
func _drain(nonce: String) -> void:
    for k in 4:
        var fr := _read()
        if fr.is_empty():
            connected = false
            return
        var op := int(fr["op"])
        if op == OP_PING:
            _write(OP_PONG, str(fr["text"]))
            continue
        if op == OP_CLOSE:
            connected = false
            return
        if str(fr["text"]).contains(nonce):
            return

static func make_frame(op: int, text: String) -> PackedByteArray:
    var b := text.to_utf8_buffer()
    var out := PackedByteArray()
    out.resize(8)
    out.encode_u32(0, op)
    out.encode_u32(4, b.size())
    out.append_array(b)
    return out

## [op, length] from an 8-byte frame header, or [] when too short / bogus.
static func parse_header(hdr: PackedByteArray) -> Array:
    if hdr.size() < 8:
        return []
    var ln := hdr.decode_u32(4)
    if ln <= 0 or ln > 65536:
        return []
    return [hdr.decode_u32(0), ln]

# ---------------------------------------------------------------- presence API

func set_menu(screen: String) -> void:
    var labels := {"title": "Main Menu", "stages": "Stage Select", "heroes": "Heroes", "upgrades": "Upgrades",
        "chests": "Chests", "items": "Items", "missions": "Missions", "achievements": "Achievements", "settings": "Settings"}
    _run_mode = false
    _set_presence(str(labels.get(screen, "Main Menu")), "v" + D.VERSION, true)

func set_run(stage_name: String, hero_name: String) -> void:
    _run_mode = true
    _run_hero = hero_name
    _set_presence(stage_name, "%s - 0 kills" % hero_name, true)

func set_run_kills(kills: int) -> void:
    if _run_mode:
        _set_presence(_details, "%s - %d kills" % [_run_hero, kills], false)

func set_result(win: bool, stage_name: String, hero_name: String) -> void:
    _run_mode = false
    _set_presence("Stage Clear!" if win else "Defeated", "%s - %s" % [stage_name, hero_name], true)

func _set_presence(details: String, state: String, reset_timer: bool) -> void:
    if _want.has("details") and str(_want["details"]) == details and str(_want["state"]) == state:
        return
    _want = {"details": details, "state": state, "reset": reset_timer}
    _want_dirty = true

func _process(_delta: float) -> void:
    if not _want_dirty or not connected:
        return
    var now := float(Time.get_ticks_msec()) / 1000.0
    if now - _last_send < THROTTLE:
        return
    _flush()

func _flush() -> void:
    _want_dirty = false
    _details = str(_want.get("details", ""))
    _state = str(_want.get("state", ""))
    if bool(_want.get("reset", false)):
        _start_unix = int(Time.get_unix_time_from_system())
    _nonce += 1
    var ns := str(_nonce)
    var act := {"details": _details, "state": _state, "timestamps": {"start": _start_unix}, "instance": false}
    var payload := {"cmd": "SET_ACTIVITY", "args": {"pid": OS.get_process_id(), "activity": act}, "nonce": ns}
    _write(OP_FRAME, JSON.stringify(payload))
    _last_send = float(Time.get_ticks_msec()) / 1000.0
    _drain(ns)

## Clear the activity (Discord keeps showing the last presence after the pipe closes unless the
## client explicitly removes it - that made the game look "still running" after closing).
func clear() -> void:
    if not connected or _f == null:
        return
    _want_dirty = false
    _nonce += 1
    var ns := str(_nonce)
    _write(OP_FRAME, clear_payload(ns))
    _drain(ns)

static func clear_payload(nonce: String) -> String:
    return '{"cmd":"SET_ACTIVITY","args":{"pid":%d},"nonce":"%s"}' % [OS.get_process_id(), nonce]

func _exit_tree() -> void:
    clear()
    connected = false
    if _f != null:
        _f.close()
        _f = null
