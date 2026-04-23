extends Node2D

@onready var progress_bar: ProgressBar = $ProgressBar
@export var next_scene_path: String = "res://Scenes/Fase-1.tscn"

var progress: Array = []

func _ready():
	progress_bar.min_value = 0
	progress_bar.max_value = 100
	progress_bar.value = 0

	ResourceLoader.load_threaded_request(next_scene_path)

func _process(delta):
	var status = ResourceLoader.load_threaded_get_status(next_scene_path, progress)

	match status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if progress.size() > 0:
				progress_bar.value = progress[0] * 100

		ResourceLoader.THREAD_LOAD_LOADED:
			var scene = ResourceLoader.load_threaded_get(next_scene_path)
			if scene:
				get_tree().change_scene_to_packed(scene)

		ResourceLoader.THREAD_LOAD_FAILED:
			print("Erro ao carregar a próxima cena.")
