extends Control
## Toko desa (toko ramuan atau rumah makan, menurut Session.shop_id). Dibuka dengan mengajak bicara penjaga toko
## di bangunannya. Harga dan hasil transaksi dihitung SERVER (docs/API.md);
## layar ini hanya menampilkan daftar dan mengirim permintaan beli/jual.
## Ikon barang dimuat dari res://games/the_last_dragon_2/assets/items/<id>.png bila ada, kalau tidak
## dipakai kotak berwarna sesuai jenis barang.

const Ujian = preload("res://games/the_last_dragon_2/scripts/ujian.gd")
const Muat = preload("res://games/the_last_dragon_2/scripts/visual/muat.gd")
const Tema := preload("res://games/the_last_dragon_2/scripts/visual/tema.gd")
const Sambung := preload("res://games/the_last_dragon_2/scripts/lokal/sambung.gd")
const WORLD_SCENE := "res://games/the_last_dragon_2/scenes/world3d.tscn"
const ITEM_ART_DIR := "res://games/the_last_dragon_2/assets/items/"
const KIND_COLORS := {
	"consumable": Color("c0504d"),
	"material": Color("8a7a55"),
	"treasure": Color("d4a72c"),
	"food": Color("c98a3c"),
	"equipment": Color("5a7fb0"),
}
const TITLES := {"toko": "Toko Ramuan", "makan": "Rumah Makan", "peralatan": "Toko Peralatan"}

var _catalog: Array = []
var _gold_label: Label
var _message: Label
var _list: VBoxContainer
var _busy := false
var _shop := "toko"
var _title: Label
const DIAMOND_GOLD := 500  # nilai satu Berlian (sama dengan DiamondGold di server)


func _ready() -> void:
	theme = Tema.tema()
	_shop = Session.shop_id if TITLES.has(Session.shop_id) else "toko"
	_build_ui()
	var res: Dictionary = await Sambung.api().shop_get(_shop)
	if not res.ok:
		_message.text = str(res.error)
		return
	_catalog = res.data.get("items", [])
	_rebuild()


func _owned(id: String) -> int:
	for item: Dictionary in Session.player.state.inventory:
		if item.id == id:
			return int(item.qty)
	return 0


func _rebuild() -> void:
	_gold_label.text = "Emas: %d   Berlian: %d   HP %d/%d" % [int(Session.player.state.gold), _owned("berlian"), int(Session.player.state.hp), int(Session.player.state.max_hp)]
	for child in _list.get_children():
		child.queue_free()
	_add_header("Beli")
	_buat_kisi()
	for def: Dictionary in _catalog:
		if int(def.buy_price) > 0 and str(def.get("shop", "")) == _shop:
			_add_row(def, "Beli", int(def.buy_price), "buy",
				int(Session.player.state.gold) < _pay(int(def.buy_price)))
	_add_header("Jual")
	_buat_kisi()
	var any_sale := false
	for def: Dictionary in _catalog:
		var owned := _owned(str(def.id))
		if int(def.sell_price) > 0 and owned > 0:
			any_sale = true
			_add_row(def, "Jual", int(def.sell_price), "sell", false, owned)
	if not any_sale:
		var empty := _make_label("Tidak ada yang bisa dijual.", 26)
		_list.add_child(empty)


func _on_trade(kind: String, id: String) -> void:
	if _busy:
		return
	_busy = true
	var res: Dictionary
	if kind == "buy":
		res = await Sambung.api().shop_buy(id, 1, _shop)
	elif kind == "barter":
		res = await Sambung.api().shop_barter(id, 1, _shop)
	else:
		res = await Sambung.api().shop_sell(id, 1, _shop)
	_busy = false
	if res.ok:
		Session.merge_server_player(res.data)
		_message.text = "Berhasil."
	else:
		_message.text = str(res.error)
	_rebuild()


func _on_eat(id: String) -> void:
	if _busy:
		return
	_busy = true
	var res: Dictionary = await Sambung.api().inventory_use(id)
	_busy = false
	if res.ok:
		Session.merge_server_player(res.data)
		_message.text = "Enak! HP bertambah."
	else:
		_message.text = str(res.error)
	_rebuild()


func _on_back() -> void:
	Muat.ke_dunia(get_tree())


# --- tampilan ---

var _kisi: GridContainer


func _buat_kisi() -> void:
	_kisi = GridContainer.new()
	_kisi.columns = 2
	_kisi.add_theme_constant_override("h_separation", 10)
	_kisi.add_theme_constant_override("v_separation", 8)
	_kisi.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_child(_kisi)


func _add_header(text: String) -> void:
	var label := _make_label(text, 32)
	label.add_theme_color_override("font_color", Color("e8c983"))
	_list.add_child(label)


func _add_row(def: Dictionary, verb: String, price: int, kind: String, disabled: bool, owned := -1) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.add_child(_icon_for(def))
	var name_text := str(def.name)
	if owned >= 0:
		name_text += "  x%d" % owned
	var price_text := "%d emas" % price
	if kind == "buy" and Ujian.shop_discount(_shop) > 0:  # sahabat penjaga toko (roadmap no. 59)
		price_text = "%d emas (potongan %d%%)" % [_pay(price), Ujian.shop_discount(_shop)]
	var label := _make_label("%s\n%s" % [name_text, price_text], 22)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var button := Button.new()
	button.text = verb
	button.disabled = disabled
	button.custom_minimum_size = Vector2(104, 62)
	button.add_theme_font_size_override("font_size", 22)
	button.pressed.connect(_on_trade.bind(kind, str(def.id)))
	if kind == "sell" and str(def.kind) == "food":  # makan langsung di tempat: HP bertambah
		var eat := Button.new()
		eat.text = "Makan"
		eat.disabled = int(Session.player.state.hp) >= int(Session.player.state.max_hp)
		eat.custom_minimum_size = Vector2(104, 62)
		eat.add_theme_font_size_override("font_size", 22)
		eat.pressed.connect(_on_eat.bind(str(def.id)))
		row.add_child(eat)
	if kind == "buy":  # Berlian bisa ditukar dengan barang apa saja
		var need := barter_cost(price)
		var swap := Button.new()
		swap.text = str(need)
		swap.disabled = _owned("berlian") < need
		swap.custom_minimum_size = Vector2(104, 62)
		swap.add_theme_font_size_override("font_size", 22)
		swap.icon = Tema.ikon("berlian")
		swap.add_theme_constant_override("icon_max_width", 24)
		swap.pressed.connect(_on_trade.bind("barter", str(def.id)))
		row.add_child(swap)
	row.add_child(button)
	_kisi.add_child(Tema.baris(row))


## Harga yang dibayar setelah potongan keakraban (sama dengan BuyAt di server).
func _pay(price: int) -> int:
	return int(floor(price * (100 - Ujian.shop_discount(_shop)) / 100.0))


## Berlian yang dibutuhkan untuk menukar satu barang berharga `price` emas.
static func barter_cost(price: int) -> int:
	return maxi(1, int(ceil(float(price) / float(DIAMOND_GOLD))))


func _icon_for(def: Dictionary) -> Control:
	var path := ITEM_ART_DIR + str(def.id) + ".png"
	if ResourceLoader.exists(path):
		var tex := TextureRect.new()
		tex.texture = load(path) as Texture2D
		tex.custom_minimum_size = Vector2(72, 72)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		return tex
	var box := ColorRect.new()
	box.color = KIND_COLORS.get(str(def.kind), Color("777777"))
	box.custom_minimum_size = Vector2(72, 72)
	return box


func _build_ui() -> void:
	Tema.latar(self)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 36)
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://games/the_last_dragon_2/scripts/layar.gd").kolom(margin, 1180.0)  # layar mendatar: isi di kolom tengah

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)

	var title := str(TITLES.get(Session.shop_id, "Toko Desa"))
	if Session.shop_keeper != "":
		title += " - " + Session.shop_keeper
	var kepala := HBoxContainer.new()
	kepala.add_theme_constant_override("separation", 14)
	box.add_child(kepala)
	_title = _make_label(title, 34)
	kepala.add_child(_title)
	_gold_label = _make_label("", 22)
	_gold_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gold_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kepala.add_child(_gold_label)
	var back := Button.new()
	back.text = "Kembali"
	back.custom_minimum_size = Vector2(150, 62)
	back.focus_mode = Control.FOCUS_NONE
	back.add_theme_font_size_override("font_size", 22)
	back.pressed.connect(_on_back)
	kepala.add_child(back)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 12)
	scroll.add_child(_list)

	_message = _make_label("", 24)
	box.add_child(_message)


func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	if font_size >= 32:
		Tema.judul(label)
	return label
