extends CanvasLayer

@onready var resume_btn = $menu_holder/resume_btn

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		visible = true
		get_tree().paused = true
		#resume_btn.grab_focus()

func _on_resume_btn_pressed() -> void:
	get_tree().paused = false
	visible = false


func _on_quit_btn_pressed() -> void:
	get_tree().quit()


func _on_restart_btn_pressed() -> void:
	# 1. Despausa o jogo para que a nova fase rode normalmente
	get_tree().paused = false
	
	# 2. Recarrega a cena atual do zero (Fase 1) ressetando pontos e vidas
	get_tree().reload_current_scene()
