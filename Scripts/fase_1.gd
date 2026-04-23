extends Control

# Variáveis de Controle
var vidas: int = 3
var pontos: int = 0
var resposta_correta: int = 0
var perguntas_respondidas: int = 0
const TOTAL_PERGUNTAS: int = 3

# Controle de Áudio
var mutado: bool = false

# Referências (Verifique se os caminhos batem com sua árvore de cenas)
@onready var vidas_label = get_node_or_null("quadro-content/VBoxContainer/VBoxContainer/vidas")
@onready var pontos_label = get_node_or_null("quadro-content/VBoxContainer/VBoxContainer/pontos")
@onready var pergunta_label = get_node_or_null("quadro-content/VBoxContainer/pergunta")
@onready var grid_respostas = get_node_or_null("quadro-content/VBoxContainer/resposta_btn")

@onready var audio_player = $AudioStreamPlayer
@onready var audio_btn = $"quadro-content/VBoxContainer/VBoxContainer/audio_btn"

func _ready():
	randomize()

	if vidas_label == null:
		print("Erro: Caminhos dos nós não encontrados!")
		return

	audio_btn.text = "🔊"

	atualizar_hud()
	gerar_pergunta()

	for botao in grid_respostas.get_children():
		if botao is Button:
			botao.pressed.connect(_ao_pressionar_botao.bind(botao))

func gerar_pergunta():
	# Verifica se já respondeu as 3 perguntas
	if perguntas_respondidas >= TOTAL_PERGUNTAS:
		vencer_fase()
		return

	var n1 = randi_range(1, 10)
	var n2 = randi_range(1, 10)
	resposta_correta = n1 + n2
	
	pergunta_label.text = "[center]" + str(n1) + " + " + str(n2) + " = ?" + "[/center]"
	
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
		pontos += 10
		perguntas_respondidas += 1
		gerar_pergunta()
	else:
		vidas -= 1
		if vidas <= 0:
			perder_fase()
		else:
			gerar_pergunta()

	atualizar_hud()

func atualizar_hud():
	var coracoes = ""

	for i in range(vidas):
		coracoes += "❤️"

	vidas_label.text = "[left]" + coracoes + "[/left]"
	pontos_label.text = "[left]Pontos: " + str(pontos) + "[/left]"

# --- Lógica de Transição de Telas ---

func vencer_fase():
	get_tree().change_scene_to_file("res://Scenes/Victory.tscn")

func perder_fase():
	get_tree().change_scene_to_file("res://Scenes/GameOver.tscn")

# --- Controle de Áudio ---

func _on_audio_btn_pressed() -> void:
	mutado = !mutado

	if mutado:
		audio_player.volume_db = -80
		audio_btn.text = "🔇"
	else:
		audio_player.volume_db = 0
		audio_btn.text = "🔊"
