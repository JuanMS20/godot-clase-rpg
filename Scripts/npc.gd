extends CharacterBody3D

## ============================================================
## NPC INTERACTIVO CON DIÁLOGO
## ============================================================

# --- DIÁLOGO ---
@export var npc_name : String = "Aldeano"
@export_multiline var dialogue_lines : Array[String] = [
	"¡Hola viajero! Bienvenido a nuestro mundo.",
	"Este es un RPG hecho en Godot 4.",
	"¿Sabías que Godot es completamente gratis y open source?",
	"¡Anímate a crear tu propio videojuego!"
]
var current_line : int = 0

# --- SEÑALES ---
signal player_entered_range(player)
signal player_exited_range()
signal dialogue_started()
signal dialogue_ended()

# --- NODOS ---
@onready var interaction_prompt : Label3D = $InteractionPrompt
@onready var dialogue_ui : Control = get_tree().root.get_node_or_null("DialogueUI")
@onready var animation_player : AnimationPlayer = $AnimationPlayer
@onready var mesh_instance : MeshInstance3D = $MeshInstance3D

# Estado
var player_ref = null
var is_talking : bool = false

# -------------------------------------------------------------------

func _ready() -> void:
	# Ocultar el prompt de interacción al inicio
	if interaction_prompt:
		interaction_prompt.visible = false
	
	# Crear la UI de diálogo si no existe
	if not dialogue_ui:
		_create_dialogue_ui()
	
	# Buscar el AnimationPlayer en la escena
	if not animation_player:
		animation_player = $AnimationPlayer

func _create_dialogue_ui() -> void:
	"""Crea la interfaz de diálogo como overlay."""
	var canvas = CanvasLayer.new()
	canvas.name = "DialogueUI"
	get_tree().root.add_child(canvas)
	
	var bg = ColorRect.new()
	bg.name = "Background"
	bg.color = Color(0.1, 0.1, 0.15, 0.85)
	bg.size = Vector2(800, 200)
	bg.position = Vector2(
		ProjectSettings.get_setting("display/window/size/viewport_width", 1280) / 2.0 - 400,
		ProjectSettings.get_setting("display/window/size/viewport_height", 720) - 220
	)
	canvas.add_child(bg)
	
	var name_label = Label.new()
	name_label.name = "NameLabel"
	name_label.text = npc_name
	name_label.add_theme_color_override("font_color", Color(0.3, 0.8, 1.0))
	name_label.add_theme_font_size_override("font_size", 20)
	name_label.position = Vector2(20, 10)
	name_label.size = Vector2(760, 30)
	bg.add_child(name_label)
	
	var text_label = Label.new()
	text_label.name = "TextLabel"
	text_label.text = ""
	text_label.add_theme_color_override("font_color", Color.WHITE)
	text_label.add_theme_font_size_override("font_size", 18)
	text_label.position = Vector2(20, 45)
	text_label.size = Vector2(760, 100)
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bg.add_child(text_label)
	
	var continue_label = Label.new()
	continue_label.name = "ContinueLabel"
	continue_label.text = "[Presiona E para continuar]"
	continue_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	continue_label.add_theme_font_size_override("font_size", 14)
	continue_label.position = Vector2(20, 155)
	continue_label.size = Vector2(760, 30)
	bg.add_child(continue_label)
	
	# Ocultar al inicio
	bg.visible = false
	
	# Cachear referencias
	dialogue_ui = canvas
	dialogue_ui.get_node("Background").visible = false

# -------------------------------------------------------------------
# DETECCIÓN DE JUGADOR (usando Area3D)
# -------------------------------------------------------------------

func _on_interaction_area_body_entered(body: Node3D) -> void:
	"""El jugador entró al rango del NPC."""
	if body.is_in_group("player") or body.name == "Player":
		player_ref = body
		player_entered_range.emit(body)
		
		# Mostrar prompt
		if interaction_prompt:
			interaction_prompt.visible = true
			interaction_prompt.text = "Presiona [E] para hablar"
		
		# Notificar al jugador
		if body.has_method("set_near_npc"):
			body.set_near_npc(self)

func _on_interaction_area_body_exited(body: Node3D) -> void:
	"""El jugador salió del rango del NPC."""
	if body.is_in_group("player") or body.name == "Player":
		player_ref = null
		player_exited_range.emit()
		
		# Ocultar prompt
		if interaction_prompt:
			interaction_prompt.visible = false
		
		# Cerrar diálogo si estaba abierto
		if is_talking:
			_end_dialogue()
		
		# Notificar al jugador
		if body.has_method("clear_near_npc"):
			body.clear_near_npc()

# -------------------------------------------------------------------
# DIÁLOGO
# -------------------------------------------------------------------

func interact(player) -> void:
	"""Llamado cuando el jugador presiona E cerca del NPC."""
	if not is_talking:
		_start_dialogue()
	else:
		_next_line()

func _start_dialogue() -> void:
	"""Inicia la conversación."""
	is_talking = true
	current_line = 0
	dialogue_started.emit()
	
	# Mostrar UI
	if dialogue_ui:
		var bg = dialogue_ui.get_node("Background")
		bg.visible = true
		var name_label = dialogue_ui.get_node("Background/NameLabel")
		name_label.text = npc_name
		_show_line()
	
	# Pausar el juego (opcional)
	# get_tree().paused = true

func _next_line() -> void:
	"""Avanza al siguiente mensaje."""
	current_line += 1
	
	if current_line < dialogue_lines.size():
		_show_line()
	else:
		_end_dialogue()

func _show_line() -> void:
	"""Muestra la línea actual en la UI."""
	if dialogue_ui and current_line < dialogue_lines.size():
		var text_label = dialogue_ui.get_node("Background/TextLabel")
		text_label.text = dialogue_lines[current_line]

func _end_dialogue() -> void:
	"""Termina la conversación."""
	is_talking = false
	current_line = 0
	dialogue_ended.emit()
	
	# Ocultar UI
	if dialogue_ui:
		dialogue_ui.get_node("Background").visible = false
	
	# Reanudar juego
	# get_tree().paused = false

# -------------------------------------------------------------------
# ANIMACIÓN (idle)
# -------------------------------------------------------------------

func _process(_delta: float) -> void:
	# Animación idle flotante mientras no se habla
	if animation_player and not is_talking:
		if not animation_player.is_playing():
			animation_player.play("idle")

func look_at_player() -> void:
	"""Rota el NPC para mirar al jugador."""
	if player_ref:
		var look_target = player_ref.global_position
		look_target.y = global_position.y
		look_at(look_target, Vector3.UP)

# -------------------------------------------------------------------
# UTILIDAD
# -------------------------------------------------------------------

func set_dialogue(new_lines: Array[String]) -> void:
	dialogue_lines = new_lines

func set_npc_name(new_name: String) -> void:
	npc_name = new_name
