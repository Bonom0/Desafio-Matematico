extends Control

# Variáveis de Controle Locais
var resposta_correta: int = 0
var perguntas_respondidas: int = 0
const TOTAL_PERGUNTAS: int = 3

# Variável para rastrear se o jogador jogou perfeitamente nesta fase
var errou_nesta_fase: bool = false

# --- Caminhos Atualizados Conforme a Nova Estrutura ---
@onready var vidas_label = get_node_or_null("quadro-content/VBoxContainer/VBoxContainer/TopoHUDContainer/vidas")
@onready var volume_slider = get_node_or_null("quadro-content/VBoxContainer/VBoxContainer/TopoHUDContainer/VolumeSlider")
@onready var pontos_label = get_node_or_null("quadro-content/VBoxContainer/VBoxContainer/pontos")

@onready var pergunta_label = get_node_or_null("quadro-content/VBoxContainer/pergunta")
@onready var grid_respostas = get_node_or_null("quadro-content/VBoxContainer/resposta_btn")
@onready var audio_player = $AudioStreamPlayer

func _ready():
	randomize()

	# Alerta de segurança caso você tenha digitado algum nome diferente na árvore
	if vidas_label == null or volume_slider == null:
		print("Erro: Verifique os nomes dentro do seu TopoHUDContainer!")
		return

	# NOTA: Não resetamos o jogo aqui para manter os pontos e vidas acumulados das fases 1 e 2

	# 1. Faz o Slider começar na posição exata que o jogador deixou
	volume_slider.value = Global.volume_salvo
	
	# 2. Aplica o áudio baseado no valor global recuperado
	_on_volume_slider_value_changed(Global.volume_salvo)
	
	# Conecta o sinal do slider via código para atualizações futuras
	volume_slider.value_changed.connect(_on_volume_slider_value_changed)

	atualizar_hud()
	gerar_pergunta()

	for botao in grid_respostas.get_children():
		if botao is Button:
			botao.pressed.connect(_ao_pressionar_botao.bind(botao))

func gerar_pergunta():
	if perguntas_respondidas >= TOTAL_PERGUNTAS:
		vencer_fase()
		return

	var n1 = randi_range(1, 12)
	var n2 = randi_range(1, 12)
	
	var tipo_operacao = randi() % 2
	
	if tipo_operacao == 0:
		resposta_correta = n1 + n2
		pergunta_label.text = "[center]" + str(n1) + " + " + str(n2) + " = ?" + "[/center]"
	else:
		if n1 < n2:
			var temp = n1
			n1 = n2
			n2 = temp
		resposta_correta = n1 - n2
		pergunta_label.text = "[center]" + str(n1) + " - " + str(n2) + " = ?" + "[/center]"
	
	var botoes = grid_respostas.get_children()
	var indice_certo = randi() % botoes.size()
	
	for i in range(botoes.size()):
		if i == indice_certo:
			botoes[i].text = str(resposta_correta)
		else:
			var erro = resposta_correta + randi_range(-3, 3)
			while erro == resposta_correta or erro < 0:
				erro = resposta_correta + randi_range(-3, 3)
			botoes[i].text = str(erro)

func _ao_pressionar_botao(botao: Button):
	if int(botao.text) == resposta_correta:
		Global.pontos += 10
		perguntas_respondidas += 1
		gerar_pergunta()
	else:
		errou_nesta_fase = true # O jogador errou, perde o direito ao bônus
		Global.vidas -= 1
		if Global.vidas <= 0:
			perder_fase()
		else:
			gerar_pergunta()

	atualizar_hud()

func atualizar_hud():
	var coracoes = ""
	for i in range(Global.vidas):
		coracoes += "❤️"

	vidas_label.text = "[left]" + coracoes + "[/left]"
	pontos_label.text = "[left]Pontos: " + str(Global.pontos) + "[/left]"

# --- Lógica de Transição de Telas ---

func vencer_fase():
	# RECOMPENSA: Se não errou e tem menos de 3 corações, ganha +1 vida
	if not errou_nesta_fase and Global.vidas < 3:
		Global.vidas += 1
		print("Perfeito! Recuperou 1 coração.")

	Global.fase_atual = 3 
	get_tree().change_scene_to_file("res://Scenes/Victory.tscn")

func perder_fase():
	get_tree().change_scene_to_file("res://Scenes/GameOver.tscn")

# --- Novo Controle de Áudio Gradual ---

func _on_volume_slider_value_changed(value: float) -> void:
	# Salva o novo valor no script Global toda vez que o jogador arrastar a bolinha
	Global.volume_salvo = value
	
	if value == 0:
		audio_player.volume_db = -80
	else:
		audio_player.volume_db = linear_to_db(value)
