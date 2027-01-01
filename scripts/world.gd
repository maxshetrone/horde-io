extends Node2D
## Arena: tiled ground, procedural props, camera follow + shake.

const Sp = preload("res://scripts/sprites.gd")

const TILE := 256.0
const GCOLS := 6
const GROWS := 10
const PROP_CHUNK := 512.0
const PROP_POOL := 26

var cam: Camera2D
var ground: Node2D
var ysort: Node2D
var tiles: Array[Sprite2D] = []
var tile_names: Array = []
var prop_cells: Array = []
var props: Array[Sprite2D] = []
var prop_chunks := {}
var _chunk_keys: Array = []
var cam_pos := Vector2.ZERO
var target := Vector2.ZERO
var shake_amt := 0.0
var tint: Color = Color(1, 1, 1)

func _ready() -> void:
    ground = Node2D.new()
    ground.z_index = -20
    add_child(ground)
    ysort = Node2D.new()
    ysort.y_sort_enabled = true
    add_child(ysort)
    cam = Camera2D.new()
    add_child(cam)
    cam.make_current()
    for i in PROP_POOL:
        var p := Sp.make_sprite("props", 0)
        p.visible = false
        ysort.add_child(p)
        props.append(p)

func setup(stage: Dictionary) -> void:
    var row: int = int(stage["tile_row"])
    tile_names = []
    for k in 4:
        tile_names.append(row * 4 + k)
    prop_cells = stage["props"]
    tint = stage.get("tint", Color(1, 1, 1))
    for ck in _chunk_keys:
        for e in prop_chunks[ck]:
            props[e[0]].visible = false
    prop_chunks.clear()
    _chunk_keys.clear()
    for s in tiles:
        s.texture = null
        s.position = Vector2(1e9, 1e9)
        s.visible = false
    target = Vector2.ZERO
    cam_pos = Vector2.ZERO
    shake_amt = 0.0
    cam.position = Vector2.ZERO
    update_view(Vector2.ZERO, 0.0)

func shake(amount: float) -> void:
    var shk: float = float(Save.setting("shake", true))
    if shk > 0.0:
        shake_amt = maxf(shake_amt, amount * shk)

func update_view(player_pos: Vector2, delta: float) -> void:
    if delta > 0.0:
        target = target.lerp(player_pos, clampf(1.0 - exp(-9.0 * delta), 0.0, 1.0))
        shake_amt = maxf(0.0, shake_amt - 42.0 * delta)
    else:
        target = player_pos
    cam_pos = target
    var sh := Vector2.ZERO
    if shake_amt > 0.05:
        sh = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * shake_amt
    cam.position = cam_pos
    cam.offset = sh
    _update_tiles()
    _update_props()

func _update_tiles() -> void:
    var vs := get_viewport_rect().size
    var cols := int(ceil(vs.x / TILE)) + 2
    var rows := int(ceil(vs.y / TILE)) + 2
    var need := cols * rows
    while tiles.size() < need:
        var ns := Sprite2D.new()
        ns.centered = false
        ns.z_index = -20
        ns.visible = false
        ns.position = Vector2(1e9, 1e9)
        ground.add_child(ns)
        tiles.append(ns)
    var origin_x: float = floorf((cam_pos.x - float(cols) * TILE * 0.5) / TILE) * TILE
    var origin_y: float = floorf((cam_pos.y - float(rows) * TILE * 0.5) / TILE) * TILE
    var idx := 0
    for gy in rows:
        for gx in cols:
            var s := tiles[idx]
            idx += 1
            var wx: float = origin_x + gx * TILE
            var wy: float = origin_y + gy * TILE
            if s.position.x != wx or s.position.y != wy:
                s.position = Vector2(wx, wy)
                var cx := int(floor(wx / TILE))
                var cy := int(floor(wy / TILE))
                var h := ((cx * 73 + cy * 131) ^ (cx * cy * 7)) & 0x7fffffff
                s.texture = Sp.tex("tiles", int(tile_names[h % 4]))
                s.scale = Vector2(TILE / 256.0, TILE / 256.0)
                s.modulate = tint
                s.visible = true
    for i in range(need, tiles.size()):
        if tiles[i].visible:
            tiles[i].visible = false
            tiles[i].position = Vector2(1e9, 1e9)

func _update_props() -> void:
    var pc := Vector2i(int(floor(cam_pos.x / PROP_CHUNK)), int(floor(cam_pos.y / PROP_CHUNK)))
    var keep := []
    for ck in _chunk_keys:
        if absi(ck.x - pc.x) > 1 or absi(ck.y - pc.y) > 1:
            for e in prop_chunks[ck]:
                props[e[0]].visible = false
            prop_chunks.erase(ck)
        else:
            keep.append(ck)
    _chunk_keys = keep
    for oy in range(-1, 2):
        for ox in range(-1, 2):
            var key := Vector2i(pc.x + ox, pc.y + oy)
            if not prop_chunks.has(key):
                _spawn_chunk(key)

func _spawn_chunk(key: Vector2i) -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = hash([key.x, key.y, 911])
    var n := rng.randi_range(0, 2)
    if n == 2 and rng.randf() < 0.55:
        n = 1
    var list := []
    for k in n:
        var slot := -1
        for i in PROP_POOL:
            if not props[i].visible:
                slot = i
                break
        if slot < 0:
            break
        var px := (float(key.x) + rng.randf()) * PROP_CHUNK
        var py := (float(key.y) + rng.randf()) * PROP_CHUNK
        if Vector2(px, py).length() < 320.0:
            continue
        var cell: String = prop_cells[rng.randi_range(0, prop_cells.size() - 1)]
        var s := props[slot]
        s.texture = Sp.tex("props", cell)
        s.offset = Sp.anchor_offset("props", cell)
        var sc: float = float(Sp.SHEETS["props"]["scale"]) * rng.randf_range(0.85, 1.15)
        s.scale = Vector2(sc, sc)
        s.position = Vector2(px, py)
        s.flip_h = rng.randf() < 0.5
        s.modulate = tint
        s.visible = true
        list.append([slot, px, py, 0])
    prop_chunks[key] = list

## Break the nearest intact prop within radius. Returns its Vector2 position or null.
func break_near(x: float, y: float, radius: float):
    var best = null
    var best_d := radius * radius
    for ck in prop_chunks:
        for e in prop_chunks[ck]:
            if int(e[3]) != 0:
                continue
            var dx: float = float(e[1]) - x
            var dy: float = float(e[2]) - y
            var d := dx * dx + dy * dy
            if d <= best_d:
                best_d = d
                best = e
    if best == null:
        return null
    best[3] = 1
    props[int(best[0])].visible = false
    return Vector2(float(best[1]), float(best[2]))
