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

	# NOTA: Não resetamos o jogo aqui para manter os pontos e vidas acumulados das fases anteriores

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

	# Escopo atualizado para incluir todas as tabuadas do 1 ao 10
	var n1 = randi_range(1, 10)
	var n2 = randi_range(1, 10)
	
	# Operação de Multiplicação
	resposta_correta = n1 * n2
	
	pergunta_label.text = "[center]" + str(n1) + " x " + str(n2) + " = ?" + "[/center]"
	
	var botoes = grid_respostas.get_children()
	var indice_certo = randi() % botoes.size()
	
	for i in range(botoes.size()):
		if i == indice_certo:
			botoes[i].text = str(resposta_correta)
		else:
			# Lógica de erro adaptada para números maiores (mistura de somas e subtrações aleatórias)
			var variacao = randi_range(2, 5) if resposta_correta > 20 else randi_range(1, 3)
			if randi() % 2 == 0:
				variacao = -variacao
				
			var erro = resposta_correta + variacao
			
			# Garante que o erro não seja igual à resposta certa, nem menor que zero, nem óbvio demais
			while erro == resposta_correta or erro <= 0:
				erro = resposta_correta + randi_range(-5, 5)
				
			botoes[i].text = str(erro)

func _ao_pressionar_botao(botao: Button):
	if int(botao.text) == resposta_correta:
		Global.pontos += 10
		perguntas_respondidas += 1
		gerar_pergunta()
	else:
		errou_nesta_fase = true # O jogador errou, perde o direito ao bônus de vida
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

	Global.fase_atual = 4 # Informa à tela de vitória que o jogador completou a Fase 4
	get_tree().change_scene_to_file("res://Scenes/Victory.tscn")

func perder_fase():
	get_tree().change_scene_to_file("res://Scenes/GameOver.tscn")

# --- Controle de Áudio Gradual com Persistência ---

func _on_volume_slider_value_changed(value: float) -> void:
	Global.volume_salvo = value # Garante a persistência do áudio
	
	if value == 0:
		audio_player.volume_db = -80
	else:
		audio_player.volume_db = linear_to_db(value)
