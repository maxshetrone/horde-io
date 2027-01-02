extends Node
## Autoload "Audio": procedural synth (music loops + cartoon SFX). Everything is original, generated at runtime.

const D = preload("res://scripts/data.gd")

const RATE := 22050
var sfx := {}
var players: Array[AudioStreamPlayer] = []
var next_p := 0
var mus: AudioStreamPlayer
var cur_track := ""
var fast := false
var music_cache := {}
## SFX + music buffers are synthesised on worker threads (a music loop is ~1M GDScript sample ops,
## which used to freeze the frame for a good while every time a new track started).
var _sfx_mutex := Mutex.new()
var _sfx_thread: Thread = null
var _mus_thread: Thread = null
var _mus_track := ""
var _mus_want := ""

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    var args := OS.get_cmdline_user_args()
    fast = args.has("--selftest") or args.has("--fast-audio")
    _make_buses()
    if fast:
        _build_sfx()
    else:
        _sfx_thread = Thread.new()
        _sfx_thread.start(_build_sfx)
    for i in 10:
        var p := AudioStreamPlayer.new()
        p.bus = "SFX"
        add_child(p)
        players.append(p)
    mus = AudioStreamPlayer.new()
    mus.bus = "Music"
    add_child(mus)
    apply_volumes()

func _make_buses() -> void:
    for bname in ["Music", "SFX"]:
        if AudioServer.get_bus_index(bname) < 0:
            AudioServer.add_bus()
            AudioServer.set_bus_name(AudioServer.bus_count - 1, bname)
            AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")

func apply_volumes() -> void:
    var mv: float = float(Save.setting("music", 0.8))
    var sv: float = float(Save.setting("sfx", 0.9))
    var mi := AudioServer.get_bus_index("Music")
    var si := AudioServer.get_bus_index("SFX")
    if mi >= 0:
        AudioServer.set_bus_volume_db(mi, linear_to_db(maxf(mv, 0.0001)))
        AudioServer.set_bus_mute(mi, mv <= 0.01)
    if si >= 0:
        AudioServer.set_bus_volume_db(si, linear_to_db(maxf(sv, 0.0001)))
        AudioServer.set_bus_mute(si, sv <= 0.01)

func play(name: String, vol_db: float = 0.0, pitch: float = 1.0) -> void:
    if fast or players.is_empty():
        return
    _sfx_mutex.lock()
    var st = sfx.get(name)
    _sfx_mutex.unlock()
    if st == null:
        return
    var p := players[next_p]
    next_p = (next_p + 1) % players.size()
    p.stream = st
    # Subtle variation: no two pops/clicks sound exactly identical.
    p.volume_db = vol_db + randf_range(-1.2, 0.0)
    p.pitch_scale = maxf(0.05, pitch + randf_range(-0.045, 0.045))
    p.play()

func music(track: String) -> void:
    if track == cur_track:
        return
    cur_track = track
    if mus != null:
        mus.stop()
    _mus_want = track
    if track == "" or fast:
        return
    if music_cache.has(track):
        _mus_want = ""
        _play_music(music_cache[track])

func _play_music(w: AudioStreamWAV) -> void:
    if mus == null or w == null:
        return
    mus.stream = w
    mus.volume_db = 0.0
    mus.play()

func _process(_delta: float) -> void:
    if _sfx_thread != null and not _sfx_thread.is_alive():
        _sfx_thread.wait_to_finish()
        _sfx_thread = null
    if _mus_thread != null and not _mus_thread.is_alive():
        var res = _mus_thread.wait_to_finish()
        _mus_thread = null
        if res != null:
            music_cache[_mus_track] = res
            if cur_track == _mus_track:
                _mus_want = ""
                _play_music(res)
    if _mus_thread == null and _mus_want != "" and not fast and not music_cache.has(_mus_want):
        _mus_track = _mus_want
        _mus_want = ""
        _mus_thread = Thread.new()
        _mus_thread.start(_get_music.bind(_mus_track))

func _exit_tree() -> void:
    if _sfx_thread != null:
        _sfx_thread.wait_to_finish()
        _sfx_thread = null
    if _mus_thread != null:
        _mus_thread.wait_to_finish()
        _mus_thread = null

func stop_all() -> void:
    if _sfx_thread != null:
        _sfx_thread.wait_to_finish()
        _sfx_thread = null
    if _mus_thread != null:
        _mus_thread.wait_to_finish()
        _mus_thread = null
    _mus_want = ""
    for p in players:
        p.stop()
        p.stream = null
        p.queue_free()
    players.clear()
    if mus != null:
        mus.stop()
        mus.stream = null
        mus.queue_free()
        mus = null
    cur_track = ""
    sfx.clear()
    music_cache.clear()

static func _mf(midi: float) -> float:
    return 440.0 * pow(2.0, (midi - 69.0) / 12.0)

func _wav(buf: PackedFloat32Array, rate: int, loop: bool = false, gain: float = 1.0) -> AudioStreamWAV:
    var n := buf.size()
    var bytes := PackedByteArray()
    bytes.resize(n * 2)
    for i in n:
        var v := clampf(buf[i] * gain, -1.0, 1.0)
        bytes.encode_s16(i * 2, int(v * 32000.0))
    var w := AudioStreamWAV.new()
    w.format = AudioStreamWAV.FORMAT_16_BITS
    w.mix_rate = rate
    w.stereo = false
    w.data = bytes
    if loop:
        w.loop_mode = AudioStreamWAV.LOOP_FORWARD
        w.loop_begin = 0
        w.loop_end = n
    return w

## wave: 0 sine, 1 triangle, 2 square(soft), 3 saw, 4 bright (sine + octave)
func _tone(buf: PackedFloat32Array, rate: int, t0: float, dur: float, f0: float, f1: float, wave: int, vol: float, decay: float = 6.0, attack: float = 0.004) -> void:
    var sr := int(t0 * rate)
    var n := int(dur * rate)
    var size := buf.size()
    if sr < 0:
        n += sr
        sr = 0
    var ph := 0.0
    var inv := 1.0 / float(rate)
    for i in n:
        var idx := sr + i
        if idx >= size:
            break
        var tt := float(i) * inv
        var f := f0 + (f1 - f0) * (float(i) / float(maxi(n, 1)))
        ph += f * inv
        ph -= floor(ph)
        var s := 0.0
        match wave:
            0:
                s = sin(ph * TAU)
            1:
                s = 1.0 - 4.0 * absf(ph - 0.5)
            2:
                s = (1.0 if ph < 0.5 else -1.0) * 0.6
            3:
                s = (2.0 * ph - 1.0) * 0.75
            _:
                s = sin(ph * TAU) + 0.35 * sin(ph * TAU * 2.0)
        var env := exp(-decay * tt) * minf(1.0, tt / maxf(attack, 0.0005))
        buf[idx] += s * vol * env

func _noise(buf: PackedFloat32Array, rate: int, t0: float, dur: float, vol: float, decay: float, lp: float = 0.5) -> void:
    var sr := int(t0 * rate)
    var n := int(dur * rate)
    var size := buf.size()
    var lv := 0.0
    var inv := 1.0 / float(rate)
    var k := clampf(1.0 - lp, 0.02, 1.0)
    var rng := RandomNumberGenerator.new()
    rng.randomize()
    for i in n:
        var idx := sr + i
        if idx >= size:
            break
        var w := rng.randf() * 2.0 - 1.0
        lv += (w - lv) * k
        buf[idx] += lv * vol * exp(-decay * float(i) * inv)

func _make_sfx(name: String, notes: Array, noises: Array = [], wave: int = 0, vol: float = 0.5, decay: float = 12.0, gain: float = 0.85) -> void:
    var total := 0.05
    for n in notes:
        total = maxf(total, float(n[0]) + float(n[1]))
    for nz in noises:
        total = maxf(total, float(nz[0]) + float(nz[1]))
    var buf := PackedFloat32Array()
    buf.resize(int(total * RATE) + 64)
    for n in notes:
        _tone(buf, RATE, float(n[0]), float(n[1]), float(n[2]), float(n[3]), wave, vol, decay)
    for nz in noises:
        _noise(buf, RATE, float(nz[0]), float(nz[1]), float(nz[2]), float(nz[3]), float(nz[4]))
    var wv := _wav(buf, RATE, false, gain)
    _sfx_mutex.lock()
    sfx[name] = wv
    _sfx_mutex.unlock()

func _build_sfx() -> void:
    _make_sfx("click", [[0.0, 0.06, 900.0, 700.0]], [], 1, 0.5, 30.0)
    _make_sfx("back", [[0.0, 0.08, 560.0, 380.0]], [], 1, 0.45, 24.0)
    _make_sfx("hover", [[0.0, 0.035, 1200.0, 1100.0]], [], 0, 0.3, 50.0)
    _make_sfx("card_pick", [[0.0, 0.09, 660.0, 660.0], [0.07, 0.12, 990.0, 990.0]], [], 1, 0.55, 14.0)
    _make_sfx("reroll", [[0.0, 0.08, 300.0, 500.0], [0.09, 0.1, 500.0, 320.0]], [[0.0, 0.1, 0.2, 20.0, 0.6]], 1, 0.4, 18.0)
    _make_sfx("levelup", [[0.0, 0.1, 523.0, 523.0], [0.08, 0.1, 659.0, 659.0], [0.16, 0.1, 784.0, 784.0], [0.24, 0.3, 1046.0, 1046.0]], [], 4, 0.5, 8.0)
    _make_sfx("evolve", [[0.0, 0.1, 392.0, 392.0], [0.09, 0.1, 523.0, 523.0], [0.18, 0.1, 659.0, 659.0], [0.27, 0.12, 784.0, 784.0], [0.38, 0.45, 1046.0, 1046.0]], [[0.3, 0.4, 0.25, 5.0, 0.3]], 4, 0.55, 6.0, 1.0)
    _make_sfx("fusion", [[0.0, 0.12, 330.0, 330.0], [0.1, 0.12, 440.0, 440.0], [0.2, 0.12, 554.0, 554.0], [0.3, 0.16, 659.0, 659.0], [0.48, 0.5, 880.0, 880.0]], [[0.35, 0.45, 0.3, 4.0, 0.25]], 4, 0.55, 5.0, 1.0)
    _make_sfx("pew", [[0.0, 0.08, 880.0, 260.0]], [], 3, 0.4, 20.0, 0.55)
    _make_sfx("pew_big", [[0.0, 0.14, 520.0, 140.0]], [], 3, 0.5, 14.0, 0.65)
    _make_sfx("zap", [[0.0, 0.12, 1400.0, 240.0]], [[0.0, 0.1, 0.3, 18.0, 0.2]], 2, 0.35, 16.0, 0.55)
    _make_sfx("petal", [[0.0, 0.05, 520.0, 620.0]], [], 0, 0.25, 34.0, 0.4)
    _make_sfx("pop_s", [[0.0, 0.06, 420.0, 900.0]], [[0.0, 0.03, 0.15, 40.0, 0.4]], 0, 0.45, 22.0, 0.7)
    _make_sfx("pop_m", [[0.0, 0.09, 300.0, 700.0]], [[0.0, 0.04, 0.2, 30.0, 0.4]], 0, 0.5, 18.0, 0.75)
    _make_sfx("pop_l", [[0.0, 0.16, 180.0, 520.0]], [[0.0, 0.08, 0.3, 18.0, 0.5]], 0, 0.55, 12.0, 0.8)
    _make_sfx("coin", [[0.0, 0.07, 1318.0, 1318.0], [0.055, 0.14, 1760.0, 1760.0]], [], 1, 0.42, 16.0)
    _make_sfx("gem", [[0.0, 0.06, 990.0, 1320.0]], [], 0, 0.3, 26.0, 0.55)
    _make_sfx("heart", [[0.0, 0.08, 523.0, 523.0], [0.07, 0.08, 784.0, 784.0], [0.14, 0.16, 1046.0, 1046.0]], [], 1, 0.45, 10.0)
    _make_sfx("magnet", [[0.0, 0.3, 200.0, 1400.0]], [], 0, 0.4, 6.0, 0.55)
    _make_sfx("bomb", [[0.0, 0.5, 120.0, 38.0]], [[0.0, 0.5, 0.6, 6.0, 0.75]], 0, 0.65, 4.0, 0.95)
    _make_sfx("explosion", [[0.0, 0.3, 150.0, 45.0]], [[0.0, 0.28, 0.45, 11.0, 0.6]], 0, 0.55, 7.0, 0.8)
    _make_sfx("spitter_shot", [[0.0, 0.1, 320.0, 170.0]], [], 1, 0.4, 16.0, 0.5)
    _make_sfx("fuse", [[0.0, 0.05, 1500.0, 1500.0], [0.1, 0.05, 1500.0, 1500.0], [0.2, 0.05, 1700.0, 1700.0]], [], 2, 0.25, 30.0, 0.4)
    _make_sfx("boss_roar", [[0.0, 0.8, 95.0, 55.0], [0.0, 0.8, 143.0, 82.0]], [[0.0, 0.8, 0.35, 2.0, 0.85]], 3, 0.42, 2.5, 0.8)
    _make_sfx("boss_slam", [[0.0, 0.35, 85.0, 32.0]], [[0.0, 0.25, 0.4, 10.0, 0.7]], 0, 0.65, 8.0, 0.85)
    _make_sfx("boss_shot", [[0.0, 0.1, 520.0, 260.0]], [], 3, 0.32, 18.0, 0.5)
    _make_sfx("horde_warn", [[0.0, 0.22, 233.0, 233.0], [0.24, 0.35, 196.0, 185.0]], [], 3, 0.42, 4.0, 0.65)
    _make_sfx("hurt", [[0.0, 0.14, 240.0, 110.0]], [], 2, 0.45, 14.0, 0.6)
    _make_sfx("die", [[0.0, 0.5, 420.0, 70.0]], [], 1, 0.55, 5.0, 0.7)
    _make_sfx("revive", [[0.0, 0.1, 392.0, 392.0], [0.09, 0.1, 587.0, 587.0], [0.18, 0.28, 880.0, 880.0]], [[0.0, 0.3, 0.15, 8.0, 0.3]], 4, 0.5, 7.0)
    _make_sfx("chest_rattle", [], [[0.0, 0.05, 0.3, 30.0, 0.5], [0.1, 0.05, 0.3, 30.0, 0.5], [0.2, 0.06, 0.35, 26.0, 0.5]], 0, 0.4, 10.0)
    _make_sfx("chest_open", [[0.0, 0.09, 523.0, 523.0], [0.08, 0.09, 659.0, 659.0], [0.16, 0.09, 784.0, 784.0], [0.24, 0.12, 1046.0, 1046.0], [0.38, 0.35, 1318.0, 1318.0]], [[0.36, 0.3, 0.2, 7.0, 0.3]], 4, 0.5, 8.0, 1.0)
    _make_sfx("purchase", [[0.0, 0.07, 880.0, 880.0], [0.06, 0.12, 1318.0, 1318.0]], [], 1, 0.45, 14.0)
    _make_sfx("deny", [[0.0, 0.08, 185.0, 185.0], [0.1, 0.12, 165.0, 165.0]], [], 2, 0.4, 12.0, 0.55)
    _make_sfx("stage_clear", [[0.0, 0.12, 523.0, 523.0], [0.11, 0.12, 659.0, 659.0], [0.22, 0.12, 784.0, 784.0], [0.33, 0.14, 1046.0, 1046.0], [0.47, 0.5, 1318.0, 1318.0]], [[0.4, 0.4, 0.2, 5.0, 0.3]], 4, 0.55, 5.0, 1.0)
    _make_sfx("defeat", [[0.0, 0.2, 392.0, 392.0], [0.18, 0.2, 349.0, 349.0], [0.36, 0.2, 311.0, 311.0], [0.54, 0.45, 261.0, 233.0]], [], 1, 0.5, 5.0, 0.7)
    _make_sfx("summon", [[0.0, 0.25, 180.0, 520.0]], [[0.0, 0.2, 0.15, 8.0, 0.6]], 0, 0.35, 8.0, 0.5)

# ---------------------------------------------------------------- music (original loops)
const _ROOTS := [48, 43, 45, 41, 48, 43, 45, 41]
const _MINOR := [false, false, true, false, false, false, true, false]
const _BASS_PAT := [0, 0, 7, 0, 12, 7, 12, 7]
const _ARP_PAT := [0, 1, 2, 1, 0, 1, 2, 1]
const _MEL_MENU := [72, 0, 76, 0, 79, 0, 76, 0, 74, 0, 71, 0, 67, 0, 0, 0, 72, 0, 76, 0, 81, 0, 79, 0, 76, 0, 72, 0, 0, 0, 0, 0,
    79, 0, 76, 0, 72, 0, 74, 0, 76, 0, 74, 0, 71, 0, 67, 0, 69, 0, 72, 0, 76, 0, 79, 0, 76, 0, 74, 0, 72, 0, 0, 0]
const _MEL_RUN := [84, 0, 0, 79, 0, 84, 88, 0, 86, 0, 83, 0, 79, 0, 0, 0, 84, 0, 88, 0, 91, 0, 88, 0, 84, 0, 79, 0, 0, 0, 0, 0,
    91, 0, 88, 0, 84, 0, 86, 0, 88, 0, 86, 0, 83, 0, 79, 0, 81, 0, 84, 0, 88, 0, 91, 0, 88, 0, 86, 0, 84, 0, 0, 0]
const _MEL_BOSS := [69, 0, 69, 72, 0, 76, 0, 72, 71, 0, 69, 0, 67, 0, 69, 0, 69, 0, 72, 0, 76, 0, 79, 0, 77, 0, 76, 0, 72, 0, 0, 0,
    74, 0, 72, 0, 71, 0, 69, 0, 67, 0, 71, 0, 74, 0, 76, 0, 77, 0, 79, 0, 81, 0, 79, 0, 76, 0, 74, 0, 71, 0, 0, 0]
const _MEL_OD := [88, 0, 88, 91, 0, 88, 0, 84, 86, 0, 88, 0, 91, 0, 93, 0, 88, 0, 88, 91, 0, 96, 0, 91, 88, 0, 86, 0, 84, 0, 0, 0,
    93, 0, 91, 0, 88, 0, 86, 0, 88, 0, 91, 0, 93, 0, 96, 0, 98, 0, 96, 0, 93, 0, 91, 0, 88, 0, 86, 0, 84, 0, 0, 0]

func _get_music(track: String) -> AudioStreamWAV:
    var rate := 16000
    var biome := ""
    if track.begins_with("run_"):
        biome = track.substr(4)
    var bpm := 112.0
    var transpose := 0
    if track == "run" or biome != "":
        bpm = 128.0
        if D.BIOME_MUSIC.has(biome):
            bpm = float(D.BIOME_MUSIC[biome][0])
            transpose = int(D.BIOME_MUSIC[biome][1])
    elif track == "boss":
        bpm = 150.0
    elif track == "overdrive":
        bpm = 164.0
    var beat := 60.0 / bpm
    var bars := 8
    var total := beat * 4.0 * float(bars)
    var buf := PackedFloat32Array()
    buf.resize(int(total * rate) + 256)
    var melody: Array = _MEL_MENU
    if track == "run" or biome != "":
        melody = _MEL_RUN
    elif track == "boss":
        melody = _MEL_BOSS
    elif track == "overdrive":
        melody = _MEL_OD
    var tense := track == "boss" or track == "overdrive"
    for b in bars:
        var root: int = _ROOTS[b]
        var bar_t := float(b) * beat * 4.0
        var minor: bool = _MINOR[b] or tense
        var ch := [root + 12, root + (15 if minor else 16), root + 19]
        for s in 8:
            var bf := _mf(float(root + _BASS_PAT[s] - 12))
            _tone(buf, rate, bar_t + float(s) * beat * 0.5, beat * 0.46, bf, bf, 1, 0.34, 7.0)
        for s in 8:
            var af := _mf(float(ch[_ARP_PAT[s]] + 12))
            _tone(buf, rate, bar_t + float(s) * beat * 0.5, beat * 0.4, af, af, 4, 0.14, 9.0)
        for s in 8:
            var m: int = melody[b * 8 + s]
            if m > 0:
                m += transpose
                var mf := _mf(float(m))
                _tone(buf, rate, bar_t + float(s) * beat * 0.55 * 0.5, beat * 0.55, mf, mf, 2, 0.16, 5.0)
                if tense:
                    _tone(buf, rate, bar_t + float(s) * beat * 0.5, beat * 0.5, mf * 0.5, mf * 0.5, 3, 0.1, 7.0)
        if track == "menu":
            for h in 4:
                _noise(buf, rate, bar_t + float(h) * beat + beat * 0.5, 0.03, 0.07, 60.0, 0.45)
            _tone(buf, rate, bar_t, 0.12, 105.0, 45.0, 0, 0.3, 16.0)
        else:
            var kicks: Array = [0, 2] if (track == "run" or biome != "") else [0, 1, 2, 3]
            for k in kicks:
                _tone(buf, rate, bar_t + float(k) * beat, 0.14, 150.0 if track == "overdrive" else 130.0, 44.0, 0, 0.5, 16.0)
            for h in 8:
                _noise(buf, rate, bar_t + float(h) * beat * 0.5, 0.035, 0.13 if h % 2 == 0 else 0.07, 60.0, 0.35)
            for sn in [1, 3]:
                _noise(buf, rate, bar_t + float(sn) * beat, 0.09, 0.26 if track == "overdrive" else 0.2, 30.0, 0.5)
    var w := _wav(buf, rate, true, 0.72)
    return w
