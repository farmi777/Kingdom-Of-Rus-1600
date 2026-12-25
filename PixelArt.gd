gdscript
class_name PixelArt
extends RefCounted

static func create_sprite(rows: Array, palette: Dictionary, pixel_scale: int = 4) -> ImageTexture:
	var h := rows.size()
	var w := rows[0].length()
	var img := Image.create(w * pixel_scale, h * pixel_scale, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	for y in range(h):
		var line: String = rows[y]
		for x in range(min(w, line.length())):
			var ch := line[x]
			if palette.has(ch):
				var col: Color = palette[ch]
				for dy in range(pixel_scale):
					for dx in range(pixel_scale):
						img.set_pixel(x * pixel_scale + dx, y * pixel_scale + dy, col)

	return ImageTexture.create_from_image(img)

static func get_player_texture() -> ImageTexture:
	var palette := {
		"O": Color("#0b0c10"),
		"M": Color("#d5dce6"),
		"S": Color("#7d899c"),
		"E": Color("#ff9c2a"),
		"R": Color("#8f1d24"),
		"D": Color("#520e14"),
		"G": Color("#dfb04a"),
		"B": Color("#241f1c")
	}
	var rows := [
		"....OOOO....",
		"...OMMMMO...",
		"...OMEMSO...",
		"...OMMMMO...",
		"....OOOO....",
		"..OORRRROO..",
		".ORRRGGRRRO.",
		".ORRRRRRRRO.",
		".ODBBBBBBDO.",
		".ODRRRRRRDO.",
		"..ODDDDDDO..",
		"...OB..BO...",
		"...OB..BO...",
		"..OOB..BOO.."
	]
	return create_sprite(rows, palette, 4)

static func get_boss_texture() -> ImageTexture:
	var palette := {
		"O": Color("#08090c"),
		"H": Color("#a4b0bf"),
		"A": Color("#343a46"),
		"L": Color("#586273"),
		"E": Color("#38dcff"),
		"F": Color("#4d3625"),
		"G": Color("#d19c34"),
		"B": Color("#1b1e24")
	}
	var rows := [
		".HO......OH.",
		".HHOOOOOOHH.",
		"..OAAAAAAO..",
		"..OAEEEEAO..",
		"..OAAAAAAO..",
		"OOFFFFFFFFOO",
		"OFFAAAAAFFFO",
		"OFFALGGALFFO",
		"OOFAAAAAAFOO",
		".OOAAAAAOO..",
		".OABBBBBBAO.",
		".OAB....BAO.",
		".OBB....BBO.",
		"OOBB....BBOO"
	]
	return create_sprite(rows, palette, 8)

static func get_slash_texture() -> ImageTexture:
	var palette := {
		"W": Color(0.92, 0.97, 1.0, 0.95),
		"B": Color(0.35, 0.82, 1.0, 0.72),
		"D": Color(0.15, 0.45, 0.85, 0.35)
	}
	var rows := [
		"DDDD........",
		".DBBWW......",
		"..DBBWWW....",
		"...DBBWWWW..",
		"....DBBWWWW.",
		"....DBBWWWW.",
		"...DBBWWWW..",
		"..DBBWWW....",
		".DBBWW......",
		"DDDD........"
	]
	return create_sprite(rows, palette, 6)
