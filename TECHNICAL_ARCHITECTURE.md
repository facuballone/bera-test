# Arquitectura y reproducción

Godot 4.5.1 estándar, GDScript, renderizador Compatibility y ventana inicial de 1280 × 720 con diseño lógico de 1920 × 1080. F11 cambia a pantalla completa. Se eligió por la combinación de [animación 2D](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html), [paso de física fijo](https://docs.godotengine.org/en/4.5/tutorials/scripting/idle_and_physics_processing.html), [soporte de mandos](https://docs.godotengine.org/en/4.5/tutorials/inputs/controllers_gamepads_joysticks.html), ejecución sin pantalla y [exportación Windows](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_windows.html). [MonoGame](https://docs.monogame.net/articles/tutorials/building_2d_games/01_what_is_monogame/index.html) también permite control fino del bucle y dibujo en C#, con más infraestructura propia para editor, importación y visor. Se evaluó por documentación y no se hizo un benchmark comparativo.

## Responsabilidades en game

| Ruta | Función |
|---|---|
| main.gd | Flujo de pantallas, física, pausa, zoom y enrutamiento de entradas |
| core/controls.gd | Dos mapas de teclado, dos índices de mando, zonas muertas y pulsos |
| core/cpu.gd | Decide cada cierto número de ticks, usa los mismos bits que un jugador |
| core/roster.gd | Estadísticas, movimientos, cancelaciones y modificadores |
| core/battle.gd | Estado, movimiento, cajas, contacto, costes, poderes, proyectiles y resultados |
| ui/poses.gd | Selección de dibujo por estado, anclas y escalas |
| ui/ring.gd | Dibujos de combatientes, partículas, esfera, destellos y cajas de inspección |
| ui/tech.gd y echo.gdshader | Guante de Facu, fragmentación del cruce, circuitos y réplica de la pose de contacto |
| ui/ari_fx.gd | Onda de guitarra, trazos de carrera y golpe, ritmo de los cabezazos y arco de Salamazo |
| ui/hud.gd e ink.gd | Marcador, menús, mapa de controles y primitivas visuales |
| stages/training.gd y mat.gdshader | Práctica, con cámara fija |
| stages/ranelagh.gd, ranelagh.png y sunset.gdshader | Paso a nivel ilustrado, hojas, luz y profundidad |
| tests | Regresiones de lógica, entradas, partidas, capturas y rendimiento |

Battle.step recibe dos máscaras y devuelve el estado observable en p, shots, cage, echo y events. El motor no lee el teclado ni consume el tiempo de renderizado. Los impactos simultáneos se recogen antes de aplicar daño. La simulación conserva distancias en unidades de pantalla y alturas positivas sobre el suelo. El render invierte Y. La fase de presentación consume eventos sin decidir el resultado.

Para otro escenario, ampliar STAGES en main.gd y los botones del menú. Cada fondo implementa change() para el contraste y frame(tick) para la animación del fondo. El índice 0 es Ranelagh y el 1 es Práctica. El selector en pausa permite previsualizar y volver al escenario anterior. Mantener los límites en el simulador.

El selector usa `pair` y cada partida conserva su copia en `lineup`. El puesto `f.id` vale 0 o 1 y determina entradas, eventos y marcador. El personaje `f.kind` determina estadísticas, poses y poderes. Facu vale 0, Joaco 1 y Ari 2. La CPU decide por puesto y consulta las habilidades del personaje. El catálogo permite editar tiempos sin cambiar el render. El audio queda para otra etapa.

## Herramientas locales

El editor y la plantilla release de x86_64 se extrajeron de la [versión oficial 4.5.1](https://github.com/godotengine/godot/releases/tag/4.5.1-stable). En una copia sin tools, instalar el editor de esa versión y extraer templates/windows_release_x86_64.exe del TPZ a tools/templates o usar la plantilla oficial instalada cambiando el preset. El script compilar.ps1 usa el editor de tools o el comando godot. Si la política local de scripts restringe PowerShell, se puede abrir project.godot en el editor y usar Proyecto → Exportar → Windows.

```powershell
$g = ".\tools\Godot_v4.5.1-stable_win64_console.exe"
& $g --path game --headless --import --frame-delay 1000
& $g --path game --headless --script res://tests/suite.gd -- --long
& $g --path game --headless --script res://tests/suite.gd -- --long --baseline
& $g --path game --headless --script res://tests/low.gd
& $g --path game --headless --script res://tests/tech.gd
& $g --path game --headless --script res://tests/ari.gd
& $g --path game --headless --script res://tests/ari_balance.gd -- --long
& $g --path game --headless --script res://tests/input.gd
& $g --path game --headless --script res://tests/matches.gd
& $g --path game --script res://tests/photos.gd -- --tech-only
& $g --path game --disable-vsync --script res://tests/perf.gd
```

En dos importaciones limpias sin interfaz, el editor de Windows 4.5.1 terminó con señal 11 después de procesar los 107 recursos. Se incorporó un margen de cierre con `--frame-delay 1000` solo al paso de importación. No modifica los tiempos del juego. Ver [opciones del ejecutable](https://docs.godotengine.org/en/4.5/tutorials/editor/command_line_tutorial.html) y [un incidente similar del editor](https://github.com/godotengine/godot/issues/111048).

El preset incrusta el paquete en el EXE. Conservar licencias de Godot, componentes y Barlow. Las carpetas characters, capturas y tools viven fuera del proyecto exportado.
