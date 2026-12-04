extends Node

const EXTRA_PACKS: Array[String] = ["graphics_audio.pck"]
const MAIN_MENU: String = "res://scenes/Menus/MainMenu/main_menu.tscn"

func _ready() -> void:
	_load_extra_packs()
	# troca de cena adiada → evita conflito de remoção de nós
	get_tree().call_deferred("change_scene_to_file", MAIN_MENU)
	# alternativa equivalente:
	# get_tree().call_deferred("change_scene_to_packed", preload(MAIN_MENU))


func _load_extra_packs() -> void:
	for pack: String in EXTRA_PACKS:
		var ok: bool = false

		# 1)  caminho usado quando se está rodando no editor ou executável desktop
		if FileAccess.file_exists("res://" + pack):
			ok = ProjectSettings.load_resource_pack("res://" + pack, false)

		# 2)  caminho para builds exportados (o .pck fica ao lado do .html/.exe)
		elif FileAccess.file_exists(pack):
			ok = ProjectSettings.load_resource_pack(pack, false)

		if not ok:
			push_warning("Falha ao carregar %s" % pack)
