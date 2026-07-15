# 🎮 CLASE GODOT RPG - GUÍA RÁPIDA PARA EL DOCENTE

## 📦 QUÉ HAY EN EL REPO

| Archivo | Ubicación | Qué hace |
|---------|-----------|----------|
| `player.gd` (NUEVO) | `Scripts/player.gd` | **REEMPLAZA** el original. Movimiento WASD + mirar mouse + saltar + correr + ANIMACIONES + detectar NPCs |
| `npc.gd` | `Scripts/npc.gd` | Script para NPC con diálogo. Se pone en cualquier escena 3D |
| `estudiante.gd` | `Scripts/estudiante.gd` | **Versión para ejercicio** — solo el esqueleto, los estudiantes completan |

---

## 🚀 INSTALACIÓN (5 minutos antes de la clase)

### 1. Clonar el repo y abrir en Godot
```
git clone https://github.com/sareo1307/IntroduccionGodot.git
```
Abrir Godot 4.7 → "Importar" → seleccionar `project.godot`

### 2. Reemplazar player.gd
Copiar el nuevo `Scripts/player.gd` del paquete al proyecto (sobrescribe el original).

### 3. (Opcional) Añadir el NPC
1. Click derecho en `Scenes/` → "Nueva escena" → nodo raíz `CharacterBody3D`, nombre `NPC`
2. Guardar como `Scenes/npc.tscn`
3. Ponerle un mesh (capsula o cilindro) para que se vea
4. Agregar un `CollisionShape3D`
5. Agregar un `Area3D` hijo (se llamará `InteractionArea`)
6. A `InteractionArea` agregarle un `CollisionShape3D` (tamaño ~3 de radio)
7. Asignar el script `Scripts/npc.gd` al nodo raíz NPC
8. Conectar señales del `Area3D`:
   - `body_entered` → `_on_interaction_area_body_entered`
   - `body_exited` → `_on_interaction_area_body_exited`
9. Arrastrar NPC a `mundo.tscn` como hijo

### 4. Agregar input de interacción
En `Proyecto → Ajustes del proyecto → Mapa de entrada`:
- Nombre: `interact` → tecla **E**
- Nombre: `sprint` → tecla **Shift**

---

## 🎯 PLAN DE CLASE (45-60 min)

| Tiempo | Tema | Qué hace el docente |
|--------|------|---------------------|
| **5 min** | ¿Qué es Godot? | Mostrar el editor, la escena `mundo.tscn`, presionar ▶️ |
| **10 min** | Escenas y nodos | Abrir `player.tscn`, explicar: `CharacterBody3D` → `CollisionShape3D` → `Camera3D` → `AnimationTree`. La jerarquía |
| **15 min** | Código del jugador | Abrir `player.gd`. Explicar: `_ready()`, `_process()`, `_physics_process()`, `Input`, `move_and_slide()`. Que los estudiantes MODIFIQUEN `SPEED` y `JUMP_VELOCITY` y vean el cambio |
| **15 min** | NPC + diálogo | Mostrar el NPC en la escena. Que los estudiantes creen SU PROPIO NPC con distintas líneas de diálogo |
| **5 min** | Asset Store | Abrir godotengine.org/asset-store, buscar "Dialogue Manager", mostrar cómo se instala un plugin |
| **5 min** | Desafío | "Agreguen 3 NPCs en el mapa, cada uno con 3 líneas de diálogo diferente" |

---

## 🔧 EXPLICACIÓN CÓDIGO (player.gd) — Lo que dices en clase

### Línea por línea clave:

```gdscript
extends CharacterBody3D
```
_Todo lo que herede de CharacterBody3D es un personaje que se mueve y detecta colisiones._

```gdscript
@onready var camera : Camera3D = $Camera3D
```
_`@onready` = espera a que el árbol de nodos esté listo. `$Camera3D` = busca un hijo con ese nombre._

```gdscript
func _ready():
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
```
_Captura el mouse para que no se salga de la ventana._

```gdscript
func _physics_process(delta):
    move_and_slide()
```
_`_physics_process` corre 60 veces por segundo (fijo). `move_and_slide()` aplica la velocidad automáticamente._

```gdscript
var input_dir := Input.get_vector("left", "right", "up", "down")
var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
```
_`Input.get_vector` lee WASD y devuelve un Vector2. Lo convertimos a dirección 3D basada en hacia dónde mira el jugador._

### Máquina de estados (animación)

```
ESTADOS: idle → walk → run → jump → fall

¿Cómo decide el código?
- ¿En el aire? → jump o fall
- ¿Corriendo (Shift)? → run
- ¿Tecla presionada? → walk
- ¿Quieto? → idle
```

_Se usa `anim_state_machine.travel("nombre")` para cambiar de animación suavemente (el motor interpola entre poses)._

---

## 🧪 EJERCICIO PARA ESTUDIANTES

```gdscript
# estudiante.gd — VERSIÓN INCOMPLETA PARA COMPLETAR EN CLASE
extends CharacterBody3D

@onready var camera = $Camera3D

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta):
	# TODO: Completar la gravedad
	# Pista: if not is_on_floor(): velocity += ...
	
	# TODO: Completar el salto
	# Pista: if Input.is_action_just_pressed("jump") and is_on_floor():
	
	# TODO: Completar el movimiento WASD
	# Pista: var input_dir := Input.get_vector("left", "right", "up", "down")
	# Pista: var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	move_and_slide()
```

**Solución:**
```gdscript
if not is_on_floor():
    velocity += get_gravity() * delta

if Input.is_action_just_pressed("jump") and is_on_floor():
    velocity.y = JUMP_VELOCITY

var input_dir := Input.get_vector("left", "right", "up", "down")
var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
if direction:
    velocity.x = direction.x * SPEED
    velocity.z = direction.z * SPEED
else:
    velocity.x = move_toward(velocity.x, 0, SPEED)
    velocity.z = move_toward(velocity.z, 0, SPEED)
```

---

## 📋 ASSET STORE — Plugins útiles para RPG

| Plugin | Para qué |
|--------|----------|
| **Dialogue Manager** (Nathan Hoad) ★25 | Diálogos ramificados con editor visual **← USA ESTE** |
| **Phantom Camera** (Ramokz) ★12 | Cámara cinemática al estilo Unity/Cinemachine |
| **TerraBrush** (spimort) ★5 | Editor de terreno con heightmap |
| **Instance Dock** (KoBeWi) ★1 | Panel para guardar escenas favoritas |

Para instalar: Asset Store → Download .zip → extraer en `addons/` → Activar en Proyecto → Plugins

---

## ⚡ TRUCOS RÁPIDOS GODOT

| Atajo | Qué hace |
|-------|----------|
| **F6** | Ejecutar escena actual |
| **Ctrl+S** | Guardar |
| **F** | Enfocar nodo seleccionado |
| **Ctrl+Shift+clic** | Selección múltiple de nodos |
| **Alt+arrastrar** | Rotar en viewport 3D |

---

## ❗ POSIBLES PROBLEMAS

| Problema | Solución |
|----------|----------|
| "El mouse no se captura" | Click en la ventana de juego primero |
| "No camina" | Verificar que el CollisionShape3D tenga forma asignada |
| "No salta" | La gravedad necesita `is_on_floor()` → el suelo necesita `StaticBody3D` + `CollisionShape3D` |
| "El AnimationTree no funciona" | Asignar AnimationPlayer al AnimationTree en el inspector |
| "El NPC no habla" | Conectar las señales `body_entered` y `body_exited` del Area3D |

---

## 📚 PARA SABER MÁS

- [Godot Docs (ES)](https://docs.godotengine.org/es/stable/)
- [Dialogue Manager GitHub](https://github.com/nathanhoad/godot_dialogue_manager)
- [Godot Asset Store](https://store.godotengine.org/)
- [GDQuest Tutorials](https://www.gdquest.com/)
