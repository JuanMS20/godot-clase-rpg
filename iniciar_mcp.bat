@echo off
REM =====================================================================
REM GODOT MCP (GoPeak) - Iniciar servidor MCP para este proyecto
REM =====================================================================
echo.
echo  🔌 Iniciando GoPeak MCP Server para Godot...
echo  ============================================
echo.

setlocal
set "GODOT_PATH=C:\Users\ASUS\bin\godot.exe"
set "GOPEAK_TOOL_PROFILE=compact"

echo  ✅ GODOT_PATH=%GODOT_PATH%
echo  ✅ Proyecto: %~dp0
echo.
echo  Presiona Ctrl+C para detener.
echo.

godot-mcp

endlocal
pause
