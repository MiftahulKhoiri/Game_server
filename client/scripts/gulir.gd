extends RefCounted
## Daftar yang mudah digeser dengan jari: geseran boleh dimulai di atas tombol atau kartu, dan tidak menekannya.

const JARAK := 20      # piksel kanvas sebelum sentuhan dianggap geseran


static func pasang(sc: ScrollContainer) -> void:
	sc.scroll_deadzone = JARAK
	lewat(sc)


## Teruskan sentuhan dari isi daftar ke wadah gesernya.
static func lewat(n: Node) -> void:
	for c in n.get_children():
		if c is Control and c.mouse_filter == Control.MOUSE_FILTER_STOP:
			c.mouse_filter = Control.MOUSE_FILTER_PASS
		lewat(c)
