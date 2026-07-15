# 🎮 Godot RPG - Clase de Introducción

**Motor:** Godot 4.7  
**Idioma:** GDScript  
**Renderizado:** Compatibility (OpenGL 3.3)  
**Físicas:** Jolt Physics

---

## 📋 ¿Qué es esto?

Un proyecto RPG 3D sencillo creado para la clase de introducción a Godot.  
Parte del repositorio original de [sareo1307/IntroduccionGodot](https://github.com/sareo1307/IntroduccionGodot).

---

## 🚀 Cómo usar

### Opción 1: Abrir directamente
```
git clone https://github.com/JuanMS20/godot-clase-rpg.git
```
Abrir Godot 4.7 → Importar → seleccionar `project.godot`

### Opción 2: Doble click
Ejecutar `inicio.bat` (Windows)

---

## 🎮 Controles del juego

| Tecla | Acción |
|-------|--------|
| **WASD** | Moverse |
| **Mouse** | Mirar alrededor |
| **ESPACIO** | Saltar |
| **SHIFT** | Correr (sprint) |
| **E** | Interactuar con NPC |
| **ESC** | Salir del juego |

---

## 📁 Estructura del proyecto

```
godot-clase-rpg/
├── Scenes/
│   ├── mundo.tscn        ★ Escena principal (mundo 3D)
│   ├── player.tscn        Escena del jugador
│   ├── explosive.tscn     Personaje animado (modelo GLB)
│   └── tree_3d.tscn       Árbol (usa addon Tree3D)
├── Scripts/
│   ├── player.gd          ★ Script del jugador (COMPLETO)
│   ├── npc.gd             Script para NPC con diálogo
│   └── estudiante.gd      ★ Ejercicio para completar en clase
├── Materials/             Materiales y texturas
├── Textures/              Texturas del terreno y árboles
├── Addons/Tree3D/         GDExtension para árboles procedurales
├── ExplosiveAnim/         Modelo animado del personaje RPG
├── project.godot          Archivo de configuración del proyecto
├── clase_godot.md         Guía de clase para el docente
├── inicio.bat             Abrir proyecto con doble click
└── iniciar_mcp.bat        Iniciar servidor MCP (GoPeak)
```

---

## 🧠 Para la clase

La guía completa está en **[clase_godot.md](clase_godot.md)** con:

- ✅ Plan de clase minuto a minuto (60 min)
- ✅ Explicación línea por línea del código
- ✅ Ejercicio para estudiantes (completar los TODO)
- ✅ Asset Store - Dialogue Manager recomendado
- ✅ Solución de problemas comunes

---

## 🔌 Godot MCP (GoPeak)

El proyecto incluye configuración para **GoPeak** (godot-mcp v2.3.8),  
un servidor MCP que permite a asistentes de IA interactuar con Godot.

```
set GODOT_PATH=C:\Users\ASUS\bin\godot.exe
godot-mcp
```

Config para VS Code / Cursor en `.vscode/mcp.json`

---

## 📦 Asset Store - Plugins recomendados para RPG

| Plugin | Autor | Para qué |
|--------|-------|----------|
| **Dialogue Manager** | Nathan Hoad | Diálogos ramificados con editor visual |
| **Phantom Camera** | Ramokz | Cámara cinemática al estilo Cinemachine |
| **TerraBrush** | spimort | Editor de terreno con heightmap |

---

## ⚠️ Notas

- Los árboles procedurales (Tree3D) se desactivaron porque la extensión GDExtension  
  no es compatible con algunas GPUs Intel. Para usarlos, habilitar en `addons/Tree3D/`.
- El archivo `RPG-Character.psd` es una textura de Photoshop que Godot no puede leer  
  directamente (solo referencia del modelo FBX original).
- El proyecto usa **Compatibility renderer** (OpenGL) para máxima compatibilidad.

---

## 📚 Recursos

- [Documentación de Godot (ES)](https://docs.godotengine.org/es/stable/)
- [Godot Asset Store](https://store.godotengine.org/)
- [Dialogue Manager](https://github.com/nathanhoad/godot_dialogue_manager)
- [GoPeak - MCP para Godot](https://github.com/HaD0Yun/Gopeak-godot-mcp)

---

*Creado para la clase de introducción a Godot - RPG sencillo*
