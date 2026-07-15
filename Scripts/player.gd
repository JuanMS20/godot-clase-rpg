extends CharacterBody3D

## ============================================================
## PLAYER RPG COMPLETO - Movimiento + Animaciones + Interacción
## ============================================================

# --- MOVIMIENTO ---
const SPEED : float = 4.0
const JUMP_VELOCITY : float = 6.0
const SPRINT_MULT : float = 1.5
var gravity : float = ProjectSettings.get_setting("physics/3d/default_gravity")
var is_sprinting : bool = false

# --- MOUSE LOOK ---
const SENSITIVITY : float = 0.003

# --- ANIMACION ---
enum AnimState { IDLE, WALK, RUN, JUMP, FALL }
var current_state : int = AnimState.IDLE
var has_animations : bool = false

# --- INTERACCIÓN ---
var near_npc = null  # NPC cerca del jugador

# --- NODOS ---
@onready var camera : Camera3D = $Camera3D
@onready var animation_tree : AnimationTree = $AnimationTree
@onready var collision_shape : CollisionShape3D = $CollisionShape3D

# -------------------------------------------------------------------

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	# Verificar si el AnimationTree está configurado correctamente
	if animation_tree and animation_tree.tree_root and animation_tree.has_method("get"):
		has_animations = true
		animation_tree.active = true
	else:
		has_animations = false
		print("⚠️ AnimationTree no configurado. El jugador funcionará sin animaciones.")

# -------------------------------------------------------------------
# ENTRADA
# -------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	# Mouse look
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * SENSITIVITY)
		camera.rotate_x(-event.relative.y * SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-75), deg_to_rad(75))
	
	# Interactuar con NPC
	if event.is_action_pressed("interact") and near_npc:
		near_npc.interact(self)

# -------------------------------------------------------------------
# PROCESO PRINCIPAL
# -------------------------------------------------------------------

func _process(_delta: float) -> void:
	# ESC para salir (pero también podríamos pausar)
	if Input.is_action_just_pressed("escape"):
		get_tree().quit()
	
	# Actualizar animaciones cada frame
	if has_animations:
		update_animations()

func _physics_process(_delta: float) -> void:
	# ---- MOVIMIENTO ----
	var current_speed := SPEED
	
	is_sprinting = Input.is_action_pressed("sprint")
	if is_sprinting and is_on_floor():
		current_speed = SPEED * SPRINT_MULT
	
	# Gravedad
	if not is_on_floor():
		velocity += get_gravity() * _delta
	
	# Salto
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	# Dirección
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, current_speed)
		velocity.z = move_toward(velocity.z, 0.0, current_speed)
	
	move_and_slide()

# -------------------------------------------------------------------
# SISTEMA DE ANIMACIONES (MÁQUINA DE ESTADOS)
# -------------------------------------------------------------------

func update_animations() -> void:
	"""Elige el estado de animación según la velocidad y si está en el suelo."""
	var new_state: int
	
	if not is_on_floor():
		# Si va subiendo → JUMP, si va cayendo → FALL
		if velocity.y > 0:
			new_state = AnimState.JUMP
		else:
			new_state = AnimState.FALL
	elif is_sprinting and velocity.length() > 0.5:
		new_state = AnimState.RUN
	elif velocity.length() > 0.3:
		new_state = AnimState.WALK
	else:
		new_state = AnimState.IDLE
	
	# Solo cambiar si es diferente al estado actual
	if new_state != current_state:
		current_state = new_state
		var anim_name: String
		match current_state:
			AnimState.IDLE: anim_name = "idle"
			AnimState.WALK: anim_name = "walk"
			AnimState.RUN:  anim_name = "run"
			AnimState.JUMP: anim_name = "jump"
			AnimState.FALL: anim_name = "fall"
		
		# Viajar al estado en el AnimationNodeStateMachine
		var playback = animation_tree.get("parameters/playback")
		if playback:
			playback.travel(anim_name)
	
	# --- Parámetros blend (opcional) ---
	# Velocidad normalizada para blend spaces 1D/2D
	var speed_param := velocity.length() / (SPEED * SPRINT_MULT)
	animation_tree.set("parameters/blend_speed", speed_param)
	
	# Dirección del movimiento para blend spaces
	var local_vel := transform.basis.inverse() * velocity
	animation_tree.set("parameters/blend_direction", Vector2(local_vel.x, -local_vel.z))

# -------------------------------------------------------------------
# INTERACCIÓN CON NPC
# -------------------------------------------------------------------

func set_near_npc(npc) -> void:
	near_npc = npc

func clear_near_npc() -> void:
	near_npc = null

# -------------------------------------------------------------------
# UTILIDAD
# -------------------------------------------------------------------

func get_current_speed() -> float:
	return velocity.length()
