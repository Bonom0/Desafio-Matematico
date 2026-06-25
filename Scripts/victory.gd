extends Control

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass 


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_quit_btn_pressed() -> void:
	get_tree().quit()


func _on_next_level_btn_pressed() -> void:
	# Calcula qual deve ser a próxima fase baseado de onde o jogador veio
	var proxima_fase = Global.fase_atual + 1
	
	# Monta o caminho textual da cena (ajuste a pasta se suas fases estiverem em outro lugar)
	var caminho_proxima_cena = "res://Scenes/Fase-" + str(proxima_fase) + ".tscn"
	
	# Verifica se o arquivo da próxima fase realmente existe no projeto
	if ResourceLoader.exists(caminho_proxima_cena):
		get_tree().change_scene_to_file(caminho_proxima_cena)
	else:
		# Se não houver uma próxima fase (ex: passou da Fase-4), volta para o Menu Principal
		print("Parabéns! Você concluiu todas as fases. Voltando ao menu.")
		get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")
