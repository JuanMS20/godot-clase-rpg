extends CharacterBody3D

## ============================================================
## ESTUDIANTE.GD — EJERCICIO PARA COMPLETAR EN CLASE
## ============================================================
## Instrucciones: completa los TODO para que el jugador
## pueda moverse, saltar y caer con gravedad.
## ============================================================

# Velocidad de movimiento (cámbiala y prueba)
const SPEED : float = 4.0
const JUMP_VELOCITY : float = 6.0

@onready var camera : Camera3D = $Camera3D

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * 0.003)
		camera.rotate_x(-event.relative.y * 0.003)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-75), deg_to_rad(75))

func _physics_process(delta: float) -> void:
	# --- TODO 1: GRAVEDAD ---
	# Si no está en el suelo, agregar gravedad a velocity
	# Pista: get_gravity() devuelve Vector3(0, -9.8, 0)
	# if not is_on_floor():
	#     velocity += ???
	
	# --- TODO 2: SALTO ---
	# Si presiona jump y está en el suelo, saltar
	# if Input.is_action_just_pressed("jump") and is_on_floor():
	#     velocity.y = ???
	
	# --- TODO 3: MOVIMIENTO WASD ---
	# Leer input y convertirlo a dirección 3D
	# var input_dir := Input.get_vector("left", "right", "up", "down")
	# var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	# if direction:
	#     velocity.x = direction.x * SPEED
	#     velocity.z = direction.z * SPEED
	# else:
	#     velocity.x = move_toward(velocity.x, 0, SPEED)
	#     velocity.z = move_toward(velocity.z, 0, SPEED)
	
	# Aplicar movimiento
	move_and_slide()
