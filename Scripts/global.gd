extends Node

var fase_atual: int = 1
var pontos: int = 0
var vidas: int = 3

# Nova variável global para salvar a preferência de volume do jogador
var volume_salvo: float = 0.5

func resetar_jogo():
	fase_atual = 1
	pontos = 0
	vidas = 3
	# NOTA: Não resetamos o volume_salvo aqui para que o jogador não precise
	# regular o áudio de novo toda vez que morrer ou reiniciar o jogo.
